import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../l10n/app_localizations.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _queryCtrl = TextEditingController();
  String _query = '';
  String _filterType = 'all'; // all, income, expense

  @override
  Widget build(BuildContext context) {
    final allTransactions = ref.watch(expenseListProvider);
    
    // Filter logic
    final results = allTransactions.where((t) {
      final matchesQuery = (t.notes ?? '').toLowerCase().contains(_query.toLowerCase()) ||
                           t.category.toLowerCase().contains(_query.toLowerCase()) ||
                           t.amount.toString().contains(_query);
      
      final matchesType = _filterType == 'all' || t.type == _filterType;
      
      return matchesQuery && matchesType;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _queryCtrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)?.translate('search_hint') ?? 'Search transactions...',
            border: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (v) => setState(() => _filterType = v),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All')),
              const PopupMenuItem(value: 'income', child: Text('Income Only')),
              const PopupMenuItem(value: 'expense', child: Text('Expense Only')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: results.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      _query.isEmpty 
                        ? (AppLocalizations.of(context)?.translate('type_to_search') ?? 'Type to search...') 
                        : (AppLocalizations.of(context)?.translate('no_results') ?? 'No results found'), 
                         style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final item = results[index];
                  final isIncome = item.type == 'income';
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isIncome ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                        child: Icon(
                          isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isIncome ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(item.category, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${DateFormat.yMMMd().format(item.date)} • ${item.notes}'),
                      trailing: Text(
                        '${item.amount.toStringAsFixed(0)} ${item.currency}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isIncome ? Colors.green : Colors.red,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ).animate(delay: (50 * index).ms).slideX().fade();
                },
              ),
      ),
    );
  }
}
