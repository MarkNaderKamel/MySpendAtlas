import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/expense_item.dart';
import '../l10n/app_localizations.dart';
import '../providers/expense_provider.dart';
import '../services/currency_service.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/sheets/add_transaction_sheet.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/mini_charts.dart';
import 'search_screen.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  DateTime selectedMonth = DateTime.now();
  String? selectedCategory;
  bool? isPaidFilter;
  String? typeFilter; // 'income', 'expense', or null

  @override
  Widget build(BuildContext context) {
    final allItems = ref.watch(expenseListProvider);
    
    // Filtering
    final filteredItems = allItems.where((e) {
      final sameMonth = e.date.year == selectedMonth.year && e.date.month == selectedMonth.month;
      final sameCategory = selectedCategory == null || e.category == selectedCategory;
      final sameStatus = isPaidFilter == null || e.isPaid == isPaidFilter;
      final sameType = typeFilter == null || e.type == typeFilter;
      return sameMonth && sameCategory && sameStatus && sameType;
    }).toList();

    // Sort by date descending
    filteredItems.sort((a, b) => b.date.compareTo(a.date));

    // Grouping
    final localeCode = Localizations.localeOf(context).languageCode;
    final groupedItems = <String, List<ExpenseItem>>{};
    for (var e in filteredItems) {
      final key = DateFormat.yMMMd(localeCode).format(e.date);
      if (!groupedItems.containsKey(key)) groupedItems[key] = [];
      groupedItems[key]!.add(e);
    }

    // Totals - Convert all amounts to EGP for proper summing
    final currencyService = ref.watch(currencyServiceProvider);
    double totalIncome = 0;
    double totalExpense = 0;
    for (var e in filteredItems) {
      // Convert amount to EGP using currency service
      final amountInEGP = currencyService.convertToEGP(e.amount, e.currency);
      if (e.type == 'income') {
        totalIncome += amountInEGP;
      } else {
        totalExpense += amountInEGP;
      }
    }
    final net = totalIncome - totalExpense;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: Text(AppLocalizations.of(context)?.translate('transaction_log') ?? 'Transaction Log'),
            floating: true,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.calendar_month),
                onPressed: () async {
                   final picked = await showDatePicker(
                     context: context,
                     initialDate: selectedMonth, 
                     firstDate: DateTime(2020), 
                     lastDate: DateTime(2030),
                     helpText: AppLocalizations.of(context)?.translate('pick_month') ?? 'Select Month'
                   );
                   if (picked != null) setState(() => selectedMonth = picked);
                },
              )
            ],
          ),
          
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Summary with Comparison Chart
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                        Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.2),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Comparison Chart
                      ComparisonChart(
                        label1: AppLocalizations.of(context)?.translate('income') ?? 'Income',
                        label2: AppLocalizations.of(context)?.translate('expense') ?? 'Expense',
                        value1: totalIncome,
                        value2: totalExpense,
                        color1: Colors.green,
                        color2: Colors.red,
                        icon1: Icons.arrow_downward,
                        icon2: Icons.arrow_upward,
                      ).animate().fadeIn().slideY(begin: -0.1),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 12),
                      // Net balance row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.account_balance_wallet, 
                            size: 20, 
                            color: net >= 0 ? Colors.blue : Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          const SizedBox(width: 8),
                          Text(AppLocalizations.of(context)?.translate('pdf_net') ?? 'Net:', style: TextStyle(color: Colors.grey[600])),
                          const SizedBox(width: 8),
                          AnimatedCounter(
                            value: net,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: net >= 0 ? Colors.blue : Colors.orange,
                            ),
                          ),
                          if (net > 0)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: const Icon(Icons.trending_up, color: Colors.green, size: 18)
                                  .animate().fadeIn().slideX(begin: -0.3),
                            ),
                        ],
                      ),
                    ],
                  ),
                ).animate().scale(),
                
                // Filters (Chips)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      FilterChip(
                        label: Text(AppLocalizations.of(context)?.translate('filter_all') ?? 'All'), 
                        selected: typeFilter == null, 
                        onSelected: (v) => setState(() => typeFilter = null)
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(AppLocalizations.of(context)?.translate('filter_income') ?? 'Income'), 
                        selected: typeFilter == 'income', 
                        onSelected: (v) => setState(() => typeFilter = v ? 'income' : null),
                        avatar: const Icon(Icons.circle, color: Colors.green, size: 12),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(AppLocalizations.of(context)?.translate('filter_expense') ?? 'Expense'), 
                        selected: typeFilter == 'expense', 
                        onSelected: (v) => setState(() => typeFilter = v ? 'expense' : null),
                        avatar: const Icon(Icons.circle, color: Colors.red, size: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // List
          groupedItems.isEmpty
            ? SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateWidget(
                  message: AppLocalizations.of(context)?.translate('no_transactions') ?? 'No transaction yet',
                  icon: Icons.receipt_long_outlined,
                  actionLabel: AppLocalizations.of(context)?.translate('add_transaction') ?? 'Add Transaction',
                  onAction: () => _showAddEditSheet(context, null),
                ),
              )
            : SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final dateKey = groupedItems.keys.elementAt(index);
                    final items = groupedItems[dateKey]!;
                    
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Text(dateKey, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                        ),
                        ...items.asMap().entries.map((entry) => _buildTransactionTile(context, entry.value).animate(delay: (50 * entry.key).ms).slideX(begin: 0.1)),
                      ],
                    );
                  },
                  childCount: groupedItems.length,
                ),
              ),
          
          const SliverPadding(padding: EdgeInsets.only(bottom: 120)), // Bottom padding for FAB and NavigationBar
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditSheet(context, null),
        label: Text(AppLocalizations.of(context)?.translate('add_new') ?? 'New Transaction'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, double value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(title, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value.toStringAsFixed(0),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(BuildContext context, ExpenseItem item) {
    final isIncome = item.type == 'income';
    final color = isIncome ? Colors.green : Colors.red;

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
            content: Text('${AppLocalizations.of(context)?.translate('delete_category_confirm') ?? 'Are you sure you want to delete this item?'}'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(AppLocalizations.of(context)?.translate('delete') ?? 'Delete', style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
         ref.read(expenseListProvider.notifier).deleteItem(item);
      },
      child: Card(
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.05),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getCategoryIcon(item.category),
              color: color,
              size: 22,
            ),
          ),
          title: Text(
            item.category, 
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(DateFormat.MMMd().format(item.date), style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              if (item.notes != null && item.notes!.isNotEmpty)
                Text(item.notes!, style: TextStyle(fontSize: 12, color: Colors.grey[500]), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncome ? '+' : '-'}${item.amount.toStringAsFixed(1)} ${item.currency}', 
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)
              ),
              if (!item.isPaid) 
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.orange.withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
                  child: Text(
                    AppLocalizations.of(context)?.translate('pending') ?? 'Pending', 
                    style: const TextStyle(fontSize: 10, color: Colors.orange, fontWeight: FontWeight.bold)
                  ),
                ),
            ],
          ),
          onTap: () => _showAddEditSheet(context, item),
          onLongPress: () => _showOptionsMenu(context, item),
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
  }

  void _showOptionsMenu(BuildContext context, ExpenseItem item) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: Text(AppLocalizations.of(context)?.translate('edit') ?? 'Edit'),
                onTap: () {
                  Navigator.pop(context);
                  _showAddEditSheet(context, item);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text(AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
                onTap: () {
                  Navigator.pop(context);
                  ref.read(expenseListProvider.notifier).deleteItem(item);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${item.category} deleted')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food': return Icons.restaurant;
      case 'Transport': return Icons.directions_car;
      case 'Salary': return Icons.work;
      case 'Freelance': return Icons.computer;
      case 'Investment': return Icons.trending_up;
      default: return Icons.category;
    }
  }

  void _showAddEditSheet(BuildContext context, ExpenseItem? item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => AddTransactionSheet(item: item),
    );
  }
}
