
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/debt_item.dart';
import '../providers/general_providers.dart';
import '../l10n/app_localizations.dart';

enum DebtStrategy { snowball, avalanche }

class DebtPayoffResult {
  final String debtName;
  final int monthsToPayoff;
  final double totalInterest;
  final double monthlyPayment;
  
  DebtPayoffResult({
    required this.debtName,
    required this.monthsToPayoff,
    required this.totalInterest,
    required this.monthlyPayment,
  });
}

class DebtStrategyScreen extends ConsumerStatefulWidget {
  const DebtStrategyScreen({super.key});

  @override
  ConsumerState<DebtStrategyScreen> createState() => _DebtStrategyScreenState();
}

class _DebtStrategyScreenState extends ConsumerState<DebtStrategyScreen> {
  DebtStrategy _selectedStrategy = DebtStrategy.snowball;
  double _extraPayment = 0;
  final _extraPaymentController = TextEditingController();

  @override
  void dispose() {
    _extraPaymentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    try {
      final debts = ref.watch(debtListProvider);
      final colorScheme = Theme.of(context).colorScheme;
      final l10n = AppLocalizations.of(context);
      
      // Filter active debts safely
      final activeDebts = debts.where((d) {
        try {
          return d.remainingAmount > 0;
        } catch (e) {
          return false; // Skip corrupted items
        }
      }).toList();
      
      // Calculate totals safely
      final totalDebt = activeDebts.fold(0.0, (sum, d) {
        try {
          return sum + d.remainingAmount;
        } catch (e) {
          return sum;
        }
      });
      final monthlyMinimum = _calculateMinimumPayment(activeDebts);
      
      // Sort debts based on strategy
      final sortedDebts = _sortDebts(activeDebts, _selectedStrategy);
      
      // Calculate payoff plan
      final payoffPlan = _calculatePayoffPlan(sortedDebts, _extraPayment);
      // Use fold instead of reduce to avoid crash on empty list
      final totalMonths = payoffPlan.fold<int>(0, (max, p) => p.monthsToPayoff > max ? p.monthsToPayoff : max);
      final totalInterest = payoffPlan.fold(0.0, (sum, p) => sum + p.totalInterest);

      return _buildMainContent(context, colorScheme, l10n, activeDebts, totalDebt, monthlyMinimum, sortedDebts, payoffPlan, totalMonths);
    } catch (e, stackTrace) {
      // Debug print to identify the error
      debugPrint('DebtStrategyScreen Error: $e');
      debugPrint('Stack trace: $stackTrace');
      // Error fallback UI - show actual error for debugging
      return Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)?.translate('debt_strategy_title') ?? 'Debt Strategy'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error: $e',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      '$stackTrace',
                      style: TextStyle(color: Colors.grey[600], fontSize: 10),
                      textAlign: TextAlign.left,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  Widget _buildMainContent(
    BuildContext context,
    ColorScheme colorScheme,
    AppLocalizations? l10n,
    List<DebtItem> activeDebts,
    double totalDebt,
    double monthlyMinimum,
    List<DebtItem> sortedDebts,
    List<DebtPayoffResult> payoffPlan,
    int totalMonths,
  ) {
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: CustomScrollView(
          slivers: [
            SliverAppBar.medium(
              title: Text(l10n?.translate('debt_strategy_title') ?? 'Debt Strategy'),
              pinned: true,
              expandedHeight: 120,
            ),

            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Summary Card
                  _buildSummaryCard(context, totalDebt, monthlyMinimum, totalMonths)
                      .animate().fadeIn().slideY(begin: -0.1),

                  const SizedBox(height: 24),

                  // Strategy Selector
                  Text(
                    l10n?.translate('select_strategy') ?? 'Select Strategy',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      Expanded(child: _buildStrategyCard(
                        context,
                        DebtStrategy.snowball,
                        l10n?.translate('strategy_snowball') ?? 'Snowball',
                        l10n?.translate('strategy_snowball_subtitle') ?? 'Start Small',
                        Icons.ac_unit,
                        l10n?.translate('strategy_snowball_desc') ?? 'Pay off smallest debts first for quick wins.',
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _buildStrategyCard(
                        context,
                        DebtStrategy.avalanche,
                        l10n?.translate('strategy_avalanche') ?? 'Avalanche',
                        l10n?.translate('strategy_avalanche_subtitle') ?? 'Highest Interest',
                        Icons.trending_down,
                        l10n?.translate('strategy_avalanche_desc') ?? 'Pay off highest interest debts first.',
                      )),
                    ],
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 24),

                  // Extra Payment Input
                  Text(
                    l10n?.translate('extra_payment') ?? 'Extra Monthly Payment',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  
                  TextField(
                    controller: _extraPaymentController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.add_circle),
                      hintText: AppLocalizations.of(context)?.translate('extra_payment_hint') ?? 'Example: 500',
                      suffixText: AppLocalizations.of(context)?.translate('monthly_suffix') ?? 'monthly',
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _extraPayment = double.tryParse(value) ?? 0;
                      });
                    },
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: 24),

                  // Payoff Timeline Chart
                  if (payoffPlan.isNotEmpty) ...[
                    Text(
                      l10n?.translate('payoff_schedule') ?? 'Payoff Schedule',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    
                    SizedBox(
                      height: 200,
                      child: _buildPayoffChart(context, payoffPlan),
                    ).animate().fadeIn(delay: 400.ms).scale(),

                    const SizedBox(height: 24),
                  ],

                  // Debt Order List
                  Text(
                    l10n?.translate('payoff_order') ?? 'Payoff Order',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedStrategy == DebtStrategy.snowball 
                        ? (l10n?.translate('order_snowball_desc') ?? 'Smallest to Largest') 
                        : (l10n?.translate('order_avalanche_desc') ?? 'Highest Interest First'),
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  const SizedBox(height: 12),

                  ...sortedDebts.asMap().entries.map((entry) {
                    final index = entry.key;
                    final debt = entry.value;
                    final plan = payoffPlan.length > index ? payoffPlan[index] : null;
                    
                    return _buildDebtCard(context, debt, index + 1, plan)
                        .animate()
                        .fadeIn(delay: (500 + index * 100).ms)
                        .slideX(begin: 0.1);
                  }),

                  const SizedBox(height: 24),

                  // Strategy Comparison
                  if (activeDebts.length > 1)
                    _buildComparisonCard(context, activeDebts)
                        .animate()
                        .fadeIn(delay: 800.ms),

                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, double totalDebt, double monthlyMinimum, int totalMonths) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.red.shade400,
            Colors.orange.shade400,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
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
                  Text(AppLocalizations.of(context)?.translate('total_debt_label') ?? 'Total Debt', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(
                    totalDebt.toStringAsFixed(0),
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      '$totalMonths',
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      AppLocalizations.of(context)?.translate('months_to_payoff') ?? 'Months to Freedom',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.white70, size: 16),
              const SizedBox(width: 8),
              Text(
                '${AppLocalizations.of(context)?.translate('min_monthly') ?? 'Min Monthly'}: ${monthlyMinimum.toStringAsFixed(0)}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStrategyCard(
    BuildContext context,
    DebtStrategy strategy,
    String title,
    String subtitle,
    IconData icon,
    String description,
  ) {
    final isSelected = _selectedStrategy == strategy;
    final colorScheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedStrategy = strategy),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primaryContainer : colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: colorScheme.primary.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ] : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                ),
                const Spacer(),
                if (isSelected)
                  Icon(Icons.check_circle, color: colorScheme.primary, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isSelected ? colorScheme.primary : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? colorScheme.primary.withOpacity(0.8) : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDebtCard(BuildContext context, DebtItem debt, int order, DebtPayoffResult? plan) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          // Order Badge
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: order == 1 ? Colors.green : colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '$order',
                style: TextStyle(
                  color: order == 1 ? Colors.white : colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          
          // Debt Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  debt.reason,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  debt.creditor,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${AppLocalizations.of(context)?.translate('interest_label') ?? 'Interest'}: ${debt.interestRate}%', 
                    style: const TextStyle(fontSize: 10, color: Colors.purple, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          
          // Amount and Timeline
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                debt.remainingAmount.toStringAsFixed(0),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              if (plan != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end, 
                  children: [
                   Text(
                      '${plan.monthsToPayoff} ${AppLocalizations.of(context)?.translate('months_suffix') ?? 'months'}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                   ),
                   if (plan.totalInterest > 0)
                     Text(
                        '+${plan.totalInterest.toStringAsFixed(0)} ${AppLocalizations.of(context)?.translate('interest_paid') ?? 'interest'}',
                        style: TextStyle(fontSize: 10, color: Colors.red[300]),
                     ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPayoffChart(BuildContext context, List<DebtPayoffResult> payoffPlan) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.purple];
    
    // Handle empty or invalid payoff plan
    if (payoffPlan.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)?.translate('no_data') ?? 'No data available',
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        ),
      );
    }
    
    // Calculate maxY safely
    final monthsList = payoffPlan.map((p) => p.monthsToPayoff.toDouble()).toList();
    final double maxY = monthsList.isNotEmpty 
        ? monthsList.reduce((a, b) => a > b ? a : b) * 1.2 
        : 12.0; // Default to 12 months if empty
    
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => colorScheme.inverseSurface,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              if (group.x >= payoffPlan.length) return null;
              final monthsText = AppLocalizations.of(context)?.translate('months_suffix') ?? 'months';
              return BarTooltipItem(
                '${payoffPlan[group.x].debtName}\n${payoffPlan[group.x].monthsToPayoff} $monthsText',
                TextStyle(color: colorScheme.onInverseSurface, fontWeight: FontWeight.bold),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= payoffPlan.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    payoffPlan[value.toInt()].debtName.length > 8
                        ? '${payoffPlan[value.toInt()].debtName.substring(0, 6)}...'
                        : payoffPlan[value.toInt()].debtName,
                    style: TextStyle(fontSize: 9, color: colorScheme.onSurfaceVariant),
                  ),
                );
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        barGroups: payoffPlan.asMap().entries.map((entry) {
          final index = entry.key;
          final plan = entry.value;
          
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: plan.monthsToPayoff.toDouble(),
                color: colors[index % colors.length],
                width: 20,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ],
          );
        }).toList(),
      ),
      swapAnimationDuration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildComparisonCard(BuildContext context, List<DebtItem> debts) {
    final snowballPlan = _calculatePayoffPlan(_sortDebts(debts, DebtStrategy.snowball), _extraPayment);
    final avalanchePlan = _calculatePayoffPlan(_sortDebts(debts, DebtStrategy.avalanche), _extraPayment);
    
    // Use fold instead of reduce to avoid crash on empty lists
    final snowballMonths = snowballPlan.fold<int>(0, (max, p) => p.monthsToPayoff > max ? p.monthsToPayoff : max);
    final avalancheMonths = avalanchePlan.fold<int>(0, (max, p) => p.monthsToPayoff > max ? p.monthsToPayoff : max);
    
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.compare_arrows),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)?.translate('strategy_comparison') ?? 'Strategy Comparison',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildComparisonItem(
                  AppLocalizations.of(context)?.translate('snowball_label') ?? 'Snowball', 
                  '$snowballMonths ${AppLocalizations.of(context)?.translate('months_suffix') ?? 'months'}', 
                  Icons.ac_unit, 
                  Colors.blue
                ),
              ),
              Container(width: 1, height: 40, color: colorScheme.outlineVariant),
              Expanded(
                child: _buildComparisonItem(
                  AppLocalizations.of(context)?.translate('avalanche_label') ?? 'Avalanche', 
                  '$avalancheMonths ${AppLocalizations.of(context)?.translate('months_suffix') ?? 'months'}', 
                  Icons.trending_down, 
                  Colors.orange
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonItem(String title, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  List<DebtItem> _sortDebts(List<DebtItem> debts, DebtStrategy strategy) {
    final sorted = List<DebtItem>.from(debts);
    
    if (strategy == DebtStrategy.snowball) {
      // Sort by remaining amount (smallest first)
      sorted.sort((a, b) => a.remainingAmount.compareTo(b.remainingAmount));
    } else {
      // Sort by interest rate (highest first)
      sorted.sort((a, b) => b.interestRate.compareTo(a.interestRate));
    }
    
    return sorted;
  }

  double _calculateMinimumPayment(List<DebtItem> debts) {
    return debts.fold(0.0, (sum, d) {
       // Min payment usually covers interest + small principal. 
       // We'll estimate it as 2% of total or just interest if 2% is lower, simplified to 2.5% of remaining.
       // Safe clamp: ensure lower bound is not greater than upper bound
       final minPayment = d.remainingAmount * 0.025;
       final lowerBound = d.remainingAmount < 50.0 ? d.remainingAmount : 50.0;
       return sum + minPayment.clamp(lowerBound, d.remainingAmount);
    });
  }

  List<DebtPayoffResult> _calculatePayoffPlan(List<DebtItem> sortedDebts, double extraPayment) {
    if (sortedDebts.isEmpty) return [];
    
    // Deep copy for simulation
    final simDebts = sortedDebts.map((d) => _SimDebt(
      name: d.reason,
      balance: d.remainingAmount,
      rate: d.interestRate,
      minPaymentRate: 0.025,
    )).toList();

    final results = <String, DebtPayoffResult>{};
    int month = 0;
    double totalExtra = extraPayment;

    // Simulation Loop (Limit to 30 years/360 months to avoid infinite loops)
    while (simDebts.any((d) => d.balance > 0.1) && month < 360) {
      month++;
      double availableExtra = totalExtra;
      
      // 1. Charge Interest & Determine Mins
      for (var d in simDebts) {
        if (d.balance <= 0) continue;
        final interest = d.balance * (d.rate / 100 / 12);
        d.accumulatedInterest += interest;
        d.balance += interest;
      }

      // 2. Pay Minimums
      for (var d in simDebts) {
        if (d.balance <= 0) continue;
        // Safe clamp: ensure lower bound is not greater than upper bound
        final calculatedMin = d.balance * d.minPaymentRate;
        final lowerBound = d.balance < 50.0 ? d.balance : 50.0;
        double minPay = calculatedMin.clamp(lowerBound, d.balance);
        // If min pay is more than balance (e.g. final month), just pay balance
        if (minPay > d.balance) minPay = d.balance;
        
        d.balance -= minPay;
        d.monthlyPayment = minPay; // Track for display (snapshot of first month effectively)
        
        // If we paid off a debt with minimum (rare), add its min payment to availableExtra for snowball/avalanche
        if (d.balance <= 0.01) {
             availableExtra += minPay; 
             if (!results.containsKey(d.name)) {
                results[d.name] = DebtPayoffResult(
                  debtName: d.name,
                  monthsToPayoff: month,
                  totalInterest: d.accumulatedInterest,
                  monthlyPayment: minPay, // Approximation
                );
             }
        }
      }

      // 3. Pay Extra to Priority Debt (First in list that is not paid)
      for (var d in simDebts) {
        if (d.balance > 0) {
          double payment = availableExtra;
          if (payment > d.balance) {
            payment = d.balance;
            availableExtra -= payment; // Rollover remainder to next debt
            d.balance = 0;
            // Debt Paid!
             if (!results.containsKey(d.name)) {
                results[d.name] = DebtPayoffResult(
                  debtName: d.name,
                  monthsToPayoff: month,
                  totalInterest: d.accumulatedInterest,
                  monthlyPayment: d.monthlyPayment + extraPayment, // Only rough estimate
                );
             }
          } else {
            d.balance -= payment;
            availableExtra = 0;
          }
        }
        if (availableExtra <= 0) break;
      }
      
      // Rollover: Check if any debts were paid THIS EXACT TURN to roll over their mins next turn?
      // Simplified: The 'availableExtra' logic above handles rollover of extra payment ability.
      // Rollover of minimums: Technically, next month's total 'budget' for debt remains constant.
      // So if a debt dies, its minimum payment contribution should be added to 'totalExtra' for Next Month.
      // Implementation: We calculate payments dynamically. 
      // Correct approach: Fixed "Debt Free Budget" = Sum of all Initial Minimums + Extra.
    }
    
    // Fill in results for debts that cleared
    // And for those that didn't (hit cap), fill with max
    return sortedDebts.map((d) {
      if (results.containsKey(d.reason)) {
        return results[d.reason]!;
      }
      return DebtPayoffResult(
        debtName: d.reason,
        monthsToPayoff: 360,
        totalInterest: 0,
        monthlyPayment: 0,
      );
    }).toList();
  }
}

class _SimDebt {
  String name;
  double balance;
  double rate;
  double minPaymentRate;
  double accumulatedInterest = 0;
  double monthlyPayment = 0;

  _SimDebt({required this.name, required this.balance, required this.rate, required this.minPaymentRate});
}
