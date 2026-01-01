import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/investment_asset.dart';
import '../providers/general_providers.dart';
import '../l10n/app_localizations.dart';
import '../services/gemini_service.dart';
import 'package:flutter_markdown/flutter_markdown.dart'; // import
import '../services/settings_service.dart';
import '../services/currency_service.dart';
import '../widgets/sheets/add_investment_sheet.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/premium_buttons.dart';

class InvestmentScreen extends ConsumerStatefulWidget {
  const InvestmentScreen({super.key});

  @override
  ConsumerState<InvestmentScreen> createState() => _InvestmentScreenState();
}

class _InvestmentScreenState extends ConsumerState<InvestmentScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int? _touchedIndex;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final assets = ref.watch(investmentListProvider);
    final baseCurrency = ref.watch(currencyProvider);
    final currencyService = ref.watch(currencyServiceProvider);
    final colorScheme = Theme.of(context).colorScheme;

    // Calculate totals - convert all assets to EGP using CurrencyService
    final totalValue = assets.fold(0.0, (sum, e) {
      final valueInOriginalCurrency = e.quantity * e.currentPrice;
      // Convert to EGP using CurrencyService for accurate rates
      return sum + currencyService.convertToEGP(valueInOriginalCurrency, e.currency);
    });
    final totalCost = assets.fold(0.0, (sum, e) {
      final costInOriginalCurrency = e.quantity * e.unitPriceAtPurchase;
      return sum + currencyService.convertToEGP(costInOriginalCurrency, e.currency);
    });
    final totalProfit = totalValue - totalCost;
    final returnPercentage = totalCost > 0 ? (totalProfit / totalCost * 100) : 0.0;

    // Group by type for pie chart (also convert to EGP)
    final typeAllocation = <String, double>{};
    for (var asset in assets) {
      final valueInEGP = currencyService.convertToEGP(asset.quantity * asset.currentPrice, asset.currency);
      typeAllocation[asset.type] = (typeAllocation[asset.type] ?? 0) + valueInEGP;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.translate('investment_portfolio') ?? 'Investment Portfolio'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: const Icon(Icons.list), text: AppLocalizations.of(context)?.translate('assets') ?? 'Assets'),
            Tab(icon: const Icon(Icons.pie_chart), text: AppLocalizations.of(context)?.translate('distribution') ?? 'Distribution'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics, color: Colors.purple),
            tooltip: 'AI Analyst',
            onPressed: () => _showAiAnalysis(context, ref, assets),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            // Portfolio Summary Card
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colorScheme.primary, colorScheme.tertiary],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppLocalizations.of(context)?.translate('total_value') ?? 'Total Value', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            '${totalValue.toStringAsFixed(0)} EGP',
                            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${totalProfit >= 0 ? "+" : ""}${totalProfit.toStringAsFixed(0)}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              '${returnPercentage >= 0 ? "+" : ""}${returnPercentage.toStringAsFixed(1)}%',
                              style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Quick stats row
                  Row(
                    children: [
                      _buildQuickStat(AppLocalizations.of(context)?.translate('assets_count') ?? 'Count', '${assets.length}'),
                      const SizedBox(width: 16),
                      _buildQuickStat(AppLocalizations.of(context)?.translate('asset_types') ?? 'Types', '${typeAllocation.length}'),
                      const SizedBox(width: 16),
                      _buildQuickStat(AppLocalizations.of(context)?.translate('capital') ?? 'Capital', totalCost.toStringAsFixed(0)),
                    ],
                  ),
                ],
              ),
            ).animate().slideY(begin: -0.2).fadeIn(),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Assets List Tab
                  _buildAssetsList(assets, context),
                  
                  // Allocation Chart Tab
                  _buildAllocationChart(typeAllocation, totalValue, context),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: GradientFloatingActionButton(
        onPressed: () => _showAddEditSheet(context, null),
        icon: const Icon(Icons.add),
        label: AppLocalizations.of(context)?.translate('new_asset_button') ?? 'New Asset',
      ),
    );
  }

  Widget _buildQuickStat(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetsList(List<InvestmentAsset> assets, BuildContext context) {
    if (assets.isEmpty) {
      return EmptyStateWidget(
        message: AppLocalizations.of(context)?.translate('no_investments') ?? 'No Investments',
        icon: Icons.trending_up,
        actionLabel: AppLocalizations.of(context)?.translate('add_investment_button') ?? 'Add Investment',
        onAction: () => _showAddEditSheet(context, null),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: assets.length,
      itemBuilder: (context, index) {
        final asset = assets[index];
        final returnPct = asset.totalPaid > 0 ? (asset.profitLoss / asset.totalPaid * 100) : 0.0;
        
        return Card(
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Hero(
              tag: 'asset_${asset.id}',
              child: CircleAvatar(
                backgroundColor: _getTypeColor(asset.type).withOpacity(0.2),
                child: Icon(_getTypeIcon(asset.type), color: _getTypeColor(asset.type), size: 20),
              ),
            ),
            title: Text(asset.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${asset.quantity} • ${asset.platform}'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${asset.currentValue.toStringAsFixed(0)} ${asset.currency}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      asset.profitLoss >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 12,
                      color: asset.profitLoss >= 0 ? Colors.green : Colors.red,
                    ),
                    Text(
                      '${returnPct.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: asset.profitLoss >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            onTap: () => _showAddEditSheet(context, asset),
          ),
        ).animate(delay: (50 * index).ms).fadeIn().slideX(begin: 0.1);
      },
    );
  }

  Widget _buildAllocationChart(Map<String, double> typeAllocation, double totalValue, BuildContext context) {
    if (typeAllocation.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context)?.translate('no_data') ?? 'No Data'));
    }

    final colorScheme = Theme.of(context).colorScheme;
    final colors = [
      colorScheme.primary,
      colorScheme.secondary,
      colorScheme.tertiary,
      colorScheme.error,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.indigo,
    ];

    final sections = typeAllocation.entries.toList().asMap().entries.map((entry) {
      final index = entry.key;
      final type = entry.value.key;
      final value = entry.value.value;
      final percentage = totalValue > 0 ? (value / totalValue * 100) : 0.0;
      final isTouched = _touchedIndex == index;
      final color = _getTypeColor(type);
      
      return PieChartSectionData(
        color: color,
        value: value,
        title: isTouched ? '${percentage.toStringAsFixed(1)}%' : '',
        radius: isTouched ? 110 : 100,
        titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
        titlePositionPercentageOffset: 0.55,
        badgeWidget: _buildBadge(type, size: isTouched ? 40 : 30, color: color),
        badgePositionPercentageOffset: 0.98,
      );
    }).toList();

    return Column(
      children: [
        const SizedBox(height: 16),
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 50,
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
        ).animate().scale(),
        
        const SizedBox(height: 24),
        
        // Legend
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: typeAllocation.length,
            itemBuilder: (context, index) {
              final type = typeAllocation.keys.elementAt(index);
              final value = typeAllocation[type]!;
              final percentage = totalValue > 0 ? (value / totalValue * 100) : 0.0;
              final color = _getTypeColor(type);
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(_getTypeIcon(type), color: color, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(type, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(value.toStringAsFixed(0), style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                        ],
                      ),
                    ),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16),
                    ),
                  ],
                ),
              ).animate(delay: (index * 100).ms).fadeIn().slideX(begin: 0.1);
            },
          ),
        ),
      ],
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'crypto':
        return Icons.currency_bitcoin;
      case 'stocks':
        return Icons.show_chart;
      case 'gold':
        return Icons.diamond;
      case 'real estate':
        return Icons.home;
      case 'bonds':
        return Icons.account_balance;
      default:
        return Icons.trending_up;
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'crypto':
        return Colors.orange;
      case 'stocks':
        return Colors.blue;
      case 'gold':
        return Colors.amber;
      case 'real estate':
        return Colors.green;
      case 'bonds':
        return Colors.purple;
      default:
        return Colors.teal;
    }
  }

  void _showAddEditSheet(BuildContext context, InvestmentAsset? asset) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => AddInvestmentSheet(item: asset),
    );
  }

  void _showAiAnalysis(BuildContext context, WidgetRef ref, List<InvestmentAsset> investments) async {
    if (investments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add investments to get AI analysis.')));
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Analyzing Portfolio...'),
            ],
          ),
        ),
      ),
    );

    // Call API
    // Add artificial delay ensuring bottom sheet animation completes
    await Future.delayed(const Duration(milliseconds: 500));
    final advice = await ref.read(geminiServiceProvider).getInvestmentAnalysis(investments, 'USD');

    if (context.mounted) {
      Navigator.pop(context); // Close loading
      _showAdviceResult(context, advice, 'AI Investment Analysis');
    }
  }

  void _showAdviceResult(BuildContext context, String advice, String title) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: Colors.purple),
                      const SizedBox(width: 8),
                      Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const Divider(),
              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  child: MarkdownBody(data: advice),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String type, {required double size, required Color color}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: color, width: 2),
      ),
      child: Center(
        child: Icon(
          _getTypeIcon(type),
          color: color,
          size: size * 0.6,
        ),
      ),
    );
  }
}

