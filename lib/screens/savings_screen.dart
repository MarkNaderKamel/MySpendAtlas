import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/savings_entry.dart';
import '../l10n/app_localizations.dart';
import '../providers/general_providers.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/mini_charts.dart';

class SavingsScreen extends ConsumerWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savings = ref.watch(savingsListProvider);
    final totalSaved = savings.fold(0.0, (sum, e) => sum + e.amount);
    final colorScheme = Theme.of(context).colorScheme;
    
    // Group by type for the chart
    final Map<String, double> byType = {};
    for (var s in savings) {
      byType[s.type] = (byType[s.type] ?? 0) + s.amount;
    }
    
    final chartData = byType.entries.map((e) => DonutChartData(
      value: e.value,
      color: _getColorForType(e.key),
      label: e.key,
    )).toList();

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: CustomScrollView(
          slivers: [
            // Hero App Bar
            SliverAppBar.large(
              title: Text(AppLocalizations.of(context)?.translate('savings_title') ?? 'Savings'),
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.secondary,
                      ],
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 50),
                        Icon(Icons.savings, size: 40, color: Colors.white.withOpacity(0.8)),
                        const SizedBox(height: 8),
                        AnimatedCounter(
                          value: totalSaved,
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          duration: const Duration(milliseconds: 1500),
                        ),
                        Text(
                          AppLocalizations.of(context)?.translate('total_savings') ?? 'Total Savings',
                          style: TextStyle(color: Colors.white.withOpacity(0.8)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // Distribution Section
            if (savings.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GlassCard(
                    child: Row(
                      children: [
                        MiniDonutChart(
                          data: chartData,
                          size: 80,
                          strokeWidth: 12,
                          center: Icon(Icons.pie_chart, size: 24, color: colorScheme.primary),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: byType.entries.map((e) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: _getColorForType(e.key),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(e.key, style: const TextStyle(fontSize: 12))),
                                  Text(
                                    '${(e.value / totalSaved * 100).toStringAsFixed(0)}%',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                ],
                              ),
                            )).toList(),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn().slideY(begin: 0.1),
                ),
              ),
            
            // List
            savings.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateWidget(
                    message: AppLocalizations.of(context)?.translate('no_savings') ?? 'No Savings',
                    icon: Icons.savings_outlined,
                    actionLabel: AppLocalizations.of(context)?.translate('add_savings_button') ?? 'Add Savings',
                    onAction: () => _showDialog(context, ref, null),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final entry = savings[index];
                        final color = _getColorForType(entry.type);
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: color.withOpacity(0.2)),
                            boxShadow: [
                              BoxShadow(
                                color: colorScheme.shadow.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(_getIconForType(entry.type), color: color),
                          ),
                          title: Text(entry.goal, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(entry.type, style: TextStyle(fontSize: 10, color: color)),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(DateFormat.yMMMd('ar').format(entry.date), 
                                    style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                                ],
                              ),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                entry.amount.toStringAsFixed(0),
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color),
                              ),
                              Text('EGP', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                            ],
                          ),
                          onTap: () => _showDialog(context, ref, entry),
                        ),
                      ).animate(delay: (index * 80).ms).fadeIn().slideX(begin: 0.1);
                    },
                    childCount: savings.length,
                  ),
                ),
              ),
          
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDialog(context, ref, null),
        icon: const Icon(Icons.add),
        label: Text(AppLocalizations.of(context)?.translate('add_savings_button') ?? 'New Savings'),
      ),
    );
  }

  Color _getColorForType(String type) {
    switch (type.toLowerCase()) {
      case 'bank':
        return Colors.blue;
      case 'cash':
        return Colors.green;
      case 'gold':
        return Colors.amber;
      case 'crypto':
        return Colors.purple;
      default:
        return Colors.teal;
    }
  }

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'bank':
        return Icons.account_balance;
      case 'cash':
        return Icons.payments;
      case 'gold':
        return Icons.workspace_premium;
      case 'crypto':
        return Icons.currency_bitcoin;
      default:
        return Icons.savings;
    }
  }

  void _showDialog(BuildContext context, WidgetRef ref, SavingsEntry? entry) {
    final goalCtrl = TextEditingController(text: entry?.goal ?? '');
    String selectedType = entry?.type ?? 'Bank';
    final amountCtrl = TextEditingController(text: entry?.amount.toString() ?? '');
    
    final types = ['Bank', 'Cash', 'Gold', 'Crypto', 'Other'];
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(entry == null 
              ? (AppLocalizations.of(context)?.translate('new_savings_title') ?? 'New Savings Goal')
              : (AppLocalizations.of(context)?.translate('edit_savings_title') ?? 'Edit Savings Goal')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: goalCtrl, 
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('goal_label') ?? 'Goal Name',
                    prefixIcon: const Icon(Icons.flag),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('savings_type_label') ?? 'Type',
                    prefixIcon: const Icon(Icons.category),
                  ),
                  items: types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setState(() => selectedType = v!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountCtrl, 
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('amount_label') ?? 'Amount',
                    prefixIcon: const Icon(Icons.attach_money),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel')
            ),
            if (entry != null)
              TextButton(
                onPressed: () {
                  ref.read(savingsListProvider.notifier).deleteItem(entry);
                  Navigator.pop(context);
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: Text(AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
              ),
            FilledButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                final newEntry = SavingsEntry(
                  id: entry?.id ?? DateTime.now().toString(),
                  date: entry?.date ?? DateTime.now(),
                  amount: double.tryParse(amountCtrl.text) ?? 0.0,
                  type: selectedType,
                  goal: goalCtrl.text,
                );
                
                if (entry == null) {
                  ref.read(savingsListProvider.notifier).addItem(newEntry);
                } else {
                  ref.read(savingsListProvider.notifier).updateItem(newEntry);
                }
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)?.translate('save') ?? 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
