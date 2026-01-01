import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/budget_item.dart';
import '../providers/budget_provider.dart';
import '../providers/dashboard_provider.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_theme.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  int _selectedMonth = DateTime.now().month;
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    final budgetList = ref.watch(budgetListProvider);
    final metrics = ref.watch(dashboardMetricsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Calculate planned amounts for selected month
    final incomeItems = budgetList.where((b) => b.type == 'Income').toList();
    final expenseItems = budgetList.where((b) => b.type != 'Income').toList();
    
    final plannedIncome = incomeItems.fold(0.0, (sum, b) => sum + (b.monthlyAmounts[_selectedMonth] ?? 0));
    final plannedExpenses = expenseItems.fold(0.0, (sum, b) => sum + (b.monthlyAmounts[_selectedMonth] ?? 0));
    final plannedSavings = plannedIncome - plannedExpenses;

    // Actual totals from dashboard
    final actualIncome = metrics['totalIncome'] ?? 0.0;
    final actualExpenses = metrics['totalExpenses'] ?? 0.0;
    final carryover = metrics['carryover'] ?? 0.0;
    final availableBalance = metrics['availableBalance'] ?? 0.0;

    // Calculate progress percentages
    final incomeProgress = plannedIncome > 0 ? (actualIncome / plannedIncome).clamp(0.0, 1.5) : 0.0;
    final expenseProgress = plannedExpenses > 0 ? (actualExpenses / plannedExpenses).clamp(0.0, 1.5) : 0.0;

    // Group expenses by category for pie chart
    final Map<String, double> expenseAllocation = {};
    for (var item in expenseItems) {
      final amount = item.monthlyAmounts[_selectedMonth] ?? 0;
      if (amount > 0) {
        expenseAllocation[item.name] = amount;
      }
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Premium Gradient Header
          SliverAppBar.medium(
            title: Text(
              AppLocalizations.of(context)?.translate('monthly_budget') ?? 'Monthly Budget',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.premiumGradient,
              ),
            ),
            actions: [
              // Month Selector
              Container(
                margin: const EdgeInsets.only(right: 8),
                child: PopupMenuButton<int>(
                  initialValue: _selectedMonth,
                  onSelected: (value) => setState(() => _selectedMonth = value),
                  itemBuilder: (context) => List.generate(12, (index) {
                    return PopupMenuItem(
                      value: index + 1,
                      child: Text(_getMonthName(index + 1)),
                    );
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _getMonthName(_selectedMonth),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        const Icon(Icons.arrow_drop_down, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Quick Stats Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        context,
                        AppLocalizations.of(context)?.translate('planned_income') ?? 'Planned Income',
                        plannedIncome,
                        Icons.trending_up,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        AppLocalizations.of(context)?.translate('planned_expenses') ?? 'Planned Expenses',
                        plannedExpenses,
                        Icons.trending_down,
                        Colors.red,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        AppLocalizations.of(context)?.translate('planned_savings') ?? 'Target Savings',
                        plannedSavings,
                        Icons.savings,
                        Colors.blue,
                      ),
                    ),
                  ],
                ).animate().fadeIn().slideY(begin: -0.1),

                const SizedBox(height: 16),

                // Carryover Banner (if there's carryover from previous month)
                if (carryover > 0)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.purple.withOpacity(isDark ? 0.3 : 0.15),
                          Colors.blue.withOpacity(isDark ? 0.2 : 0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.purple.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.account_balance_wallet, color: Colors.purple, size: 24),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context)?.translate('carryover_from_previous') ?? 'Carryover from Previous Month',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${AppLocalizations.of(context)?.translate('available_balance') ?? 'Available'}: ${availableBalance.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.white70 : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '+${carryover.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 50.ms).slideY(begin: 0.1),

                const SizedBox(height: 24),

                // Budget vs Actual Section
                Text(
                  AppLocalizations.of(context)?.translate('budget_vs_actual') ?? 'Budget vs Actual',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Income Progress Card
                _buildProgressCard(
                  context,
                  AppLocalizations.of(context)?.translate('income') ?? 'Income',
                  plannedIncome,
                  actualIncome,
                  incomeProgress,
                  Colors.green,
                  Icons.arrow_upward,
                ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.05),

                const SizedBox(height: 12),

                // Expense Progress Card
                _buildProgressCard(
                  context,
                  AppLocalizations.of(context)?.translate('expenses') ?? 'Expenses',
                  plannedExpenses,
                  actualExpenses,
                  expenseProgress,
                  expenseProgress > 1.0 ? Colors.red : Colors.orange,
                  Icons.arrow_downward,
                  isOverBudget: expenseProgress > 1.0,
                ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.05),

                const SizedBox(height: 24),

                // Budget Allocation Pie Chart
                if (expenseAllocation.isNotEmpty) ...[
                  Text(
                    AppLocalizations.of(context)?.translate('expense_allocation') ?? 'Expense Allocation',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  
                  SizedBox(
                    height: 200,
                    child: _buildPieChart(expenseAllocation, plannedExpenses),
                  ).animate().fadeIn(delay: 300.ms).scale(),

                  const SizedBox(height: 16),

                  // Legend
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: expenseAllocation.keys.map((name) {
                      final index = expenseAllocation.keys.toList().indexOf(name);
                      final color = _getChartColor(index);
                      return _buildLegendItem(name, color);
                    }).toList(),
                  ),

                  const SizedBox(height: 24),
                ],

                // Budget Items List
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)?.translate('budget_items') ?? 'Budget Items',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () => _showAddDialog(context),
                      child: Text(AppLocalizations.of(context)?.translate('add') ?? 'Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Income Items
                if (incomeItems.isNotEmpty) ...[
                  _buildSectionLabel(context, AppLocalizations.of(context)?.translate('income_sources') ?? 'Income Sources', Colors.green),
                  ...incomeItems.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    return _buildBudgetItemCard(context, item, true)
                        .animate(delay: (400 + index * 50).ms).fadeIn().slideX(begin: 0.05);
                  }),
                  const SizedBox(height: 16),
                ],

                // Expense Items
                if (expenseItems.isNotEmpty) ...[
                  _buildSectionLabel(context, AppLocalizations.of(context)?.translate('expense_categories') ?? 'Expense Categories', Colors.red),
                  ...expenseItems.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    return _buildBudgetItemCard(context, item, false)
                        .animate(delay: (500 + index * 50).ms).fadeIn().slideX(begin: 0.05);
                  }),
                ],

                const SizedBox(height: 120), // Bottom padding for FAB and NavigationBar
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton: ElevatedButton(
        onPressed: () => _showAddDialog(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          elevation: 6,
        ),
        child: Text(
          AppLocalizations.of(context)?.translate('add_budget_item') ?? 'Add Budget Item',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, double value, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value.toStringAsFixed(0),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white70 : Colors.grey[600],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    String label,
    double planned,
    double actual,
    double progress,
    Color color,
    IconData icon, {
    bool isOverBudget = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final percentage = (progress * 100).toStringAsFixed(0);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        '${AppLocalizations.of(context)?.translate('planned') ?? 'Planned'}: ${planned.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      if (isOverBudget)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            AppLocalizations.of(context)?.translate('over_budget') ?? 'Over!',
                            style: const TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold),
                          ),
                        ),
                      Text(
                        actual.toStringAsFixed(0),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '$percentage%',
                    style: TextStyle(fontSize: 12, color: color),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: color.withOpacity(0.1),
              color: color,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart(Map<String, double> allocation, double total) {
    final sections = allocation.entries.toList().asMap().entries.map((entry) {
      final index = entry.key;
      final name = entry.value.key;
      final value = entry.value.value;
      final percentage = total > 0 ? (value / total * 100) : 0.0;
      final isTouched = _touchedIndex == index;
      
      return PieChartSectionData(
        color: _getChartColor(index),
        value: value,
        title: isTouched ? '${percentage.toStringAsFixed(1)}%' : '',
        radius: isTouched ? 80 : 70,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
        titlePositionPercentageOffset: 0.55,
      );
    }).toList();

    return PieChart(
      PieChartData(
        sections: sections,
        centerSpaceRadius: 40,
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
    );
  }

  Widget _buildLegendItem(String name, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(name, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: color,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetItemCard(BuildContext context, BudgetItem item, bool isIncome) {
    final monthlyAmount = item.monthlyAmounts[_selectedMonth] ?? 0;
    final color = isIncome ? Colors.green : Colors.red;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isIncome ? Icons.attach_money : _getExpenseIcon(item.type),
            color: color,
            size: 20,
          ),
        ),
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          item.type,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        trailing: Text(
          monthlyAmount.toStringAsFixed(0),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        onTap: () => _showEditDialog(context, item),
      ),
    );
  }

  Color _getChartColor(int index) {
    final colors = [
      const Color(0xFF7C3AED),
      const Color(0xFF06B6D4),
      const Color(0xFFF59E0B),
      const Color(0xFFF43F5E),
      const Color(0xFF10B981),
      const Color(0xFF3B82F6),
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
    ];
    return colors[index % colors.length];
  }

  IconData _getExpenseIcon(String type) {
    if (type == 'Fixed Expense') return Icons.lock_clock;
    return Icons.money_off;
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  void _showAddDialog(BuildContext context) {
    _showItemSheet(context, null);
  }

  void _showEditDialog(BuildContext context, BudgetItem item) {
    _showItemSheet(context, item);
  }

  void _showItemSheet(BuildContext context, BudgetItem? existingItem) {
    final nameController = TextEditingController(text: existingItem?.name ?? '');
    final amountController = TextEditingController(
      text: existingItem != null ? (existingItem.monthlyAmounts[_selectedMonth] ?? 0).toString() : '',
    );
    String type = existingItem?.type ?? 'Fixed Expense';
    bool applyToAllMonths = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 24,
              left: 24,
              right: 24,
              top: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                Text(
                  existingItem == null 
                    ? (AppLocalizations.of(context)?.translate('add_budget_item') ?? 'Add Budget Item')
                    : (AppLocalizations.of(context)?.translate('edit_budget_item') ?? 'Edit Budget Item'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Type Selector
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('item_type') ?? 'Type',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: ['Income', 'Fixed Expense', 'Variable Expense']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (val) => setSheetState(() => type = val!),
                ),
                const SizedBox(height: 16),

                // Name Field
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('item_name') ?? 'Item Name',
                    prefixIcon: const Icon(Icons.label),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),

                // Amount Field
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('monthly_amount') ?? 'Monthly Amount',
                    prefixIcon: const Icon(Icons.attach_money),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),

                // Apply to all months toggle
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)?.translate('apply_all_months') ?? 'Apply to all months'),
                  subtitle: Text(
                    applyToAllMonths 
                      ? (AppLocalizations.of(context)?.translate('same_amount_monthly') ?? 'Same amount every month')
                      : (AppLocalizations.of(context)?.translate('current_month_only') ?? 'Current month only'),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  value: applyToAllMonths,
                  onChanged: (val) => setSheetState(() => applyToAllMonths = val),
                ),
                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    if (existingItem != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ref.read(budgetListProvider.notifier).deleteItem(existingItem);
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.delete, color: Colors.red),
                          label: Text(
                            AppLocalizations.of(context)?.translate('delete') ?? 'Delete',
                            style: const TextStyle(color: Colors.red),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                            side: const BorderSide(color: Colors.red),
                          ),
                        ),
                      ),
                    if (existingItem != null) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: () {
                          final amount = double.tryParse(amountController.text) ?? 0.0;
                          final Map<int, double> amounts = {};
                          
                          if (applyToAllMonths) {
                            for (int i = 1; i <= 12; i++) {
                              amounts[i] = amount;
                            }
                          } else {
                            // Keep existing amounts, update only selected month
                            if (existingItem != null) {
                              amounts.addAll(existingItem.monthlyAmounts);
                            }
                            amounts[_selectedMonth] = amount;
                          }

                          final newItem = BudgetItem(
                            id: existingItem?.id ?? DateTime.now().toString(),
                            type: type,
                            name: nameController.text,
                            monthlyAmounts: amounts,
                          );
                          newItem.calculateAnnualTotal();

                          if (existingItem == null) {
                            ref.read(budgetListProvider.notifier).addItem(newItem);
                          } else {
                            ref.read(budgetListProvider.notifier).updateItem(newItem);
                          }
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.save),
                        label: Text(AppLocalizations.of(context)?.translate('save') ?? 'Save'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
