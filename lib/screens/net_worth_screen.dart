import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/general_providers.dart';
import '../services/settings_service.dart';
import '../services/net_worth_service.dart';
import '../services/currency_service.dart';
import '../models/net_worth_snapshot.dart';
import 'ai_advisor_screen.dart';

class NetWorthScreen extends ConsumerStatefulWidget {
  const NetWorthScreen({super.key});

  @override
  ConsumerState<NetWorthScreen> createState() => _NetWorthScreenState();
}

class _NetWorthScreenState extends ConsumerState<NetWorthScreen> {
  int _selectedPeriod = 6; // months
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    final investments = ref.watch(investmentListProvider);
    final savings = ref.watch(savingsListProvider);
    final debts = ref.watch(debtListProvider);
    final currency = ref.watch(currencyProvider);
    final currencyService = ref.watch(currencyServiceProvider);
    final colorScheme = Theme.of(context).colorScheme;

    // Calculate current values - convert all to EGP using CurrencyService
    final totalInvestments = investments.fold(0.0, (sum, i) {
      final valueInOriginalCurrency = i.quantity * i.currentPrice;
      return sum + currencyService.convertToEGP(valueInOriginalCurrency, i.currency);
    });
    final totalSavings = savings.fold(0.0, (sum, s) => sum + s.amount);
    final totalDebts = debts.fold(0.0, (sum, d) => sum + d.remainingAmount);
    
    final totalAssets = totalInvestments + totalSavings;
    final totalLiabilities = totalDebts;
    final netWorth = totalAssets - totalLiabilities;

    // Generate historical data from provider
    final historicalData = ref.watch(netWorthProvider);
    
    // Log current snapshot if screen is viewed (Simple mechanism for tracking)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(netWorthProvider.notifier).logSnapshot(totalAssets, totalLiabilities);
    });

    // Calculate change
    double previousNetWorth = 0;
    // Find the latest snapshot before today if available, or just take the first in history
    if (historicalData.length > 1) {
       // history is sorted by date ascending
       // last item is likely today if we just logged it. So compare with 2nd last?
       // Or compare with 30 days ago?
       // Let's compare with start of selected period.
       final now = DateTime.now();
       final startDate = DateTime(now.year, now.month - _selectedPeriod, now.day);
       
       // Find snapshot closest to start date
       final startSnapshot = historicalData.firstWhere(
         (s) => s.date.isAfter(startDate),
         orElse: () => historicalData.first,
       );
       
       if (startSnapshot.date.isBefore(DateTime(now.year, now.month, now.day))) {
          previousNetWorth = startSnapshot.netWorth;
       }
    }

    final change = netWorth - previousNetWorth;
    final changePercent = previousNetWorth != 0 ? (change / previousNetWorth) * 100 : 0;
    
    // Filter history for chart based on selected period
    final chartData = historicalData.where((s) {
       final diff = DateTime.now().difference(s.date).inDays;
       return diff <= _selectedPeriod * 30;
    }).toList();

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar.medium(
              title: Text(AppLocalizations.of(context)?.translate('net_worth') ?? 'Net Worth'),
              actions: [
                 IconButton(
                  icon: const Icon(Icons.psychology, color: Colors.indigo),
                  tooltip: 'AI Advisor',
                  onPressed: () {
                     final contextStr = 'Net Worth: $netWorth $currency\nAssets: $totalAssets $currency\nLiabilities: $totalDebts $currency';
                     Navigator.push(context, MaterialPageRoute(
                       builder: (_) => AiAdvisorScreen(
                         initialQuery: 'Analyze my net worth health.',
                         contextData: contextStr,
                       ),
                     ));
                  },
                ),
              ],
              expandedHeight: 120,
              floating: true,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        netWorth >= 0 ? colorScheme.tertiary.withOpacity(0.2) : colorScheme.error.withOpacity(0.2),
                        colorScheme.surface,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Net Worth Card
                  _buildNetWorthCard(context, netWorth, change, changePercent.toDouble(), currency)
                      .animate().fadeIn().slideY(begin: -0.1),

                  const SizedBox(height: 24),

                  // Period Selector
                  _buildPeriodSelector(context),

                  const SizedBox(height: 16),

                  // Trend Chart
                  Text(AppLocalizations.of(context)?.translate('net_worth_trend') ?? 'Net Worth Trend', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  SizedBox(
                    height: 220,
                    child: _buildTrendChart(context, chartData, netWorth),
                  ).animate().fadeIn(delay: 200.ms).scale(),

                  const SizedBox(height: 32),

                  // Asset Distribution
                  Text(AppLocalizations.of(context)?.translate('asset_liability_dist') ?? 'Assets vs Liabilities', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  // Assets Section
                  _buildSectionCard(
                    context,
                    AppLocalizations.of(context)?.translate('assets') ?? 'Assets',
                    totalAssets,
                    currency,
                    colorScheme.tertiary,
                    [
                      _AssetItem(AppLocalizations.of(context)?.translate('legend_investments') ?? 'Investments', totalInvestments, Icons.trending_up, colorScheme.primary),
                      _AssetItem(AppLocalizations.of(context)?.translate('legend_savings') ?? 'Savings', totalSavings, Icons.savings, colorScheme.secondary),
                    ],
                  ).animate().fadeIn(delay: 300.ms).slideX(),

                  const SizedBox(height: 16),

                  // Liabilities Section
                  _buildSectionCard(
                    context,
                    AppLocalizations.of(context)?.translate('liabilities') ?? 'Liabilities',
                    totalLiabilities,
                    currency,
                    colorScheme.error,
                    [
                      _AssetItem(AppLocalizations.of(context)?.translate('legend_debts') ?? 'Debts', totalDebts, Icons.money_off, Colors.orange),
                    ],
                  ).animate().fadeIn(delay: 400.ms).slideX(),

                  const SizedBox(height: 24),

                  // Net Worth Breakdown Pie Chart
                  Text(AppLocalizations.of(context)?.translate('relative_dist') ?? 'Relative Distribution', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  SizedBox(
                    height: 200,
                    child: _buildDistributionChart(context, totalInvestments, totalSavings, totalDebts),
                  ).animate().fadeIn(delay: 500.ms).scale(),

                  const SizedBox(height: 32),

                  // Tips
                  _buildTipsCard(context, netWorth, totalAssets, totalLiabilities)
                      .animate().fadeIn(delay: 600.ms),

                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetWorthCard(BuildContext context, double netWorth, double change, double changePercent, String currency) {
    final isPositive = netWorth >= 0;
    final isGrowing = change >= 0;
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isPositive 
              ? [colorScheme.tertiary, colorScheme.primary]
              : [colorScheme.error, Colors.orange.shade800],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: (isPositive ? Colors.green : Colors.red).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(AppLocalizations.of(context)?.translate('current_net_worth_label') ?? 'Current Net Worth', style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            '${netWorth.toStringAsFixed(0)} $currency',
            style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isGrowing ? Icons.arrow_upward : Icons.arrow_downward,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '${isGrowing ? "+" : ""}${change.toStringAsFixed(0)} (${changePercent.toStringAsFixed(1)}%)',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 4),
                Text(
                  AppLocalizations.of(context)?.translate('last_n_months').replaceAll('{count}', '$_selectedPeriod') ?? 'Last $_selectedPeriod Months',
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Row(
      children: [
        _buildPeriodChip(context, 3, AppLocalizations.of(context)?.translate('period_3m') ?? '3 Months'),
        const SizedBox(width: 8),
        _buildPeriodChip(context, 6, AppLocalizations.of(context)?.translate('period_6m') ?? '6 Months'),
        const SizedBox(width: 8),
        _buildPeriodChip(context, 12, AppLocalizations.of(context)?.translate('period_1y') ?? '1 Year'),
      ],
    );
  }

  Widget _buildPeriodChip(BuildContext context, int months, String label) {
    final isSelected = _selectedPeriod == months;
    final colorScheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedPeriod = months);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildTrendChart(BuildContext context, List<NetWorthSnapshot> data, double currentValue) {
    final colorScheme = Theme.of(context).colorScheme;
    
    if (data.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context)?.translate('no_data') ?? 'No sufficient data'));
    }

    final spots = data.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.netWorth);
    }).toList();
    
    // Add current value at the end (if not already there)
    // Actually, historicalData contains data from DB, which includes today's snapshot if logged.
    
    final minY = spots.isEmpty ? 0.0 : spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) * 0.9;
    final maxY = spots.isEmpty ? 1000.0 : spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.1;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (maxY - minY) > 0 ? (maxY - minY) / 4 : 1.0,
          getDrawingHorizontalLine: (value) => FlLine(
            color: colorScheme.outlineVariant.withOpacity(0.3),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: data.length > 4 ? (data.length / 4).ceil().toDouble() : 1.0,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= data.length) return const SizedBox();
                 final date = data[value.toInt()].date;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    DateFormat.MMM(Localizations.localeOf(context).languageCode).format(date),
                    style: TextStyle(fontSize: 10, color: colorScheme.onSurfaceVariant),
                  ),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minY: minY,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: colorScheme.tertiary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: index == spots.length - 1 ? 6 : 3,
                  color: colorScheme.tertiary,
                  strokeWidth: 2,
                  strokeColor: colorScheme.surface,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colorScheme.tertiary.withOpacity(0.3),
                  colorScheme.tertiary.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => colorScheme.inverseSurface,
            getTooltipItems: (spots) {
              return spots.map((spot) {
                final index = spot.spotIndex;
                String dateStr = '';
                if (index < data.length) {
                  dateStr = DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(data[index].date);
                }
                return LineTooltipItem(
                  '${spot.y.toStringAsFixed(0)}\n$dateStr',
                  TextStyle(color: colorScheme.onInverseSurface, fontWeight: FontWeight.bold),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }


  Widget _buildSectionCard(
    BuildContext context,
    String title,
    double total,
    String currency,
    Color color,
    List<_AssetItem> items,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              Text(
                '${total.toStringAsFixed(0)} $currency',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(item.icon, color: item.color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(item.name)),
                Text(
                  '${item.value.toStringAsFixed(0)} $currency',
                  style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildDistributionChart(BuildContext context, double investments, double savings, double debts) {
    final total = investments + savings + debts;
    if (total == 0) return Center(child: Text(AppLocalizations.of(context)?.translate('no_data') ?? 'No data'));

    final colorScheme = Theme.of(context).colorScheme;
    final sections = [
      if (investments > 0)
        PieChartSectionData(
          color: colorScheme.primary,
          value: investments,
          title: _touchedIndex == 0 ? '${(investments / total * 100).toStringAsFixed(0)}%' : '',
          radius: _touchedIndex == 0 ? 90 : 80,
          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      if (savings > 0)
        PieChartSectionData(
          color: colorScheme.tertiary, // Savings = Green usually
          value: savings,
          title: _touchedIndex == 1 ? '${(savings / total * 100).toStringAsFixed(0)}%' : '',
          radius: _touchedIndex == 1 ? 90 : 80,
          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      if (debts > 0)
        PieChartSectionData(
          color: colorScheme.error,
          value: debts,
          title: _touchedIndex == 2 ? '${(debts / total * 100).toStringAsFixed(0)}%' : '',
          radius: _touchedIndex == 2 ? 90 : 80,
          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
    ];

    return Row(
      children: [
        // Legend
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLegendItem(AppLocalizations.of(context)?.translate('legend_investments') ?? 'Investments', colorScheme.primary, investments / total * 100),
              const SizedBox(height: 8),
              _buildLegendItem(AppLocalizations.of(context)?.translate('legend_savings') ?? 'Savings', colorScheme.tertiary, savings / total * 100),
              const SizedBox(height: 8),
              _buildLegendItem(AppLocalizations.of(context)?.translate('legend_debts') ?? 'Debts', colorScheme.error, debts / total * 100),
            ],
          ),
        ),
        // Chart
        SizedBox(
          width: 160,
          height: 160,
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 30,
              sectionsSpace: 2,
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      _touchedIndex = null;
                      return;
                    }
                    _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color, double percent) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 13)),
        const Spacer(),
        Text('${percent.toStringAsFixed(0)}%', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildTipsCard(BuildContext context, double netWorth, double assets, double liabilities) {
    final colorScheme = Theme.of(context).colorScheme;
    String tip;
    IconData icon;
    Color color;

    if (liabilities > assets) {
      tip = AppLocalizations.of(context)?.translate('tip_liability_high') ?? 'Liabilities exceed assets.';
      icon = Icons.warning_amber;
      color = colorScheme.error;
    } else if (liabilities > assets * 0.5) {
      tip = AppLocalizations.of(context)?.translate('tip_debt_high') ?? 'High debt ratio.';
      icon = Icons.info_outline;
      color = Colors.orange;
    } else if (netWorth > 0) {
      tip = AppLocalizations.of(context)?.translate('tip_good') ?? 'Good standing!';
      icon = Icons.check_circle;
      color = colorScheme.tertiary;
    } else {
      tip = AppLocalizations.of(context)?.translate('tip_emergency') ?? 'Build emergency fund.';
      icon = Icons.lightbulb;
      color = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(tip, style: TextStyle(color: color, fontSize: 14, height: 1.4)),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _generateHistoricalData(double currentValue, int months) {
    // Generate simulated historical data
    // In production, this would come from stored snapshots
    final List<Map<String, dynamic>> data = [];
    final now = DateTime.now();
    
    for (int i = months; i > 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      // Simulate some growth/variation
      final variation = 1 + (i - months / 2) * 0.02;
      final value = currentValue * variation * (0.85 + (months - i) / months * 0.15);
      
      data.add({
        'date': date,
        'value': value,
      });
    }
    
    return data;
  }
}

class _AssetItem {
  final String name;
  final double value;
  final IconData icon;
  final Color color;

  _AssetItem(this.name, this.value, this.icon, this.color);
}
