import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/settings_service.dart';

class CategoryManagementScreen extends ConsumerWidget {
  const CategoryManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)?.translate('manage_categories_title') ?? 'Manage Categories'),
          bottom: TabBar(
            tabs: [
              Tab(text: AppLocalizations.of(context)?.translate('tab_expenses') ?? 'Expenses'),
              Tab(text: AppLocalizations.of(context)?.translate('tab_income') ?? 'Income'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _CategoryList(isExpense: true),
            _CategoryList(isExpense: false),
          ],
        ),
      ),
    );
  }
}

class _CategoryList extends ConsumerWidget {
  final bool isExpense;

  const _CategoryList({required this.isExpense});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = isExpense ? expenseCategoriesProvider : incomeCategoriesProvider;
    final categories = ref.watch(provider);

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: categories.isEmpty
            ? Center(child: Text(AppLocalizations.of(context)?.translate('no_categories') ?? 'No categories'))
            : ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  return ListTile(
                    leading: Icon(isExpense ? Icons.output : Icons.input, 
                      color: isExpense ? Colors.red : Colors.green),
                    title: Text(cat),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.grey),
                      onPressed: () => _confirmDelete(context, ref, cat),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        backgroundColor: isExpense ? Colors.red : Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(isExpense 
            ? (AppLocalizations.of(context)?.translate('add_expense_category') ?? 'Add Expense Category')
            : (AppLocalizations.of(context)?.translate('add_income_category') ?? 'Add Income Category')),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: AppLocalizations.of(context)?.translate('category_name') ?? 'Category Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel')),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.isNotEmpty) {
                ref.read(isExpense ? expenseCategoriesProvider.notifier : incomeCategoriesProvider.notifier)
                   .addCategory(ctrl.text);
                Navigator.pop(c);
              }
            },
            child: Text(AppLocalizations.of(context)?.translate('add_action') ?? 'Add'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String category) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(AppLocalizations.of(context)?.translate('delete_category_title') ?? 'Delete Category'),
        content: Text((AppLocalizations.of(context)?.translate('delete_category_confirm') ?? 'Delete "{category}"?').replaceAll('{category}', category)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel')),
          TextButton(
            onPressed: () {
              ref.read(isExpense ? expenseCategoriesProvider.notifier : incomeCategoriesProvider.notifier)
                 .removeCategory(category);
              Navigator.pop(c);
            },
            child: Text(AppLocalizations.of(context)?.translate('delete') ?? 'Delete', style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
