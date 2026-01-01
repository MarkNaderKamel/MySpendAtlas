import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/subscription_item.dart';
import '../providers/subscription_provider.dart';
import '../utils/app_theme.dart';
import '../l10n/app_localizations.dart';

class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  ConsumerState<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  @override
  Widget build(BuildContext context) {
    final subscriptions = ref.watch(subscriptionListProvider);
    final monthlyCost = ref.watch(monthlySubscriptionCostProvider);
    final yearlyCost = ref.watch(yearlySubscriptionCostProvider);
    final upcoming = ref.watch(upcomingSubscriptionsProvider);

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: CustomScrollView(
          slivers: [
            // Premium Header
            SliverAppBar.large(
              title: Text(AppLocalizations.of(context)?.translate('subscriptions') ?? 'Subscriptions'),
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.auto_fix_high, color: Colors.white),
                  tooltip: 'Auto-detect subscriptions',
                  onPressed: () => _showDetectionDialog(),
                ),
              ],
            ),
            
            // Cost Summary Cards
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildCostCard(
                        context,
                        AppLocalizations.of(context)?.translate('monthly') ?? 'Monthly',
                        monthlyCost,
                        const Color(0xFF7C3AED),
                        Icons.calendar_month,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildCostCard(
                        context,
                        AppLocalizations.of(context)?.translate('yearly') ?? 'Yearly',
                        yearlyCost,
                        const Color(0xFF06B6D4),
                        Icons.calendar_today,
                      ),
                    ),
                  ],
                ).animate().fadeIn().slideY(begin: -0.1),
              ),
            ),

            // Upcoming Section
            if (upcoming.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '${AppLocalizations.of(context)?.translate('upcoming') ?? 'Due Soon'} (${upcoming.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFF59E0B),
                    ),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildSubscriptionTile(upcoming[index], isUpcoming: true)
                      .animate(delay: (index * 50).ms).fadeIn().slideX(begin: 0.05),
                  childCount: upcoming.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
            ],

            // All Subscriptions
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '${AppLocalizations.of(context)?.translate('all') ?? 'All'} (${subscriptions.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // Subscription List
            subscriptions.isEmpty
                ? SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.subscriptions_outlined, size: 80, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            AppLocalizations.of(context)?.translate('no_subscriptions') ?? 'No subscriptions yet',
                            style: TextStyle(color: Colors.grey[600], fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () => _showAddDialog(),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Subscription'),
                          ),
                        ],
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildSubscriptionTile(subscriptions[index])
                          .animate(delay: (index * 50).ms).fadeIn().slideX(begin: 0.05),
                      childCount: subscriptions.length,
                    ),
                  ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(),
        backgroundColor: const Color(0xFF7C3AED),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          AppLocalizations.of(context)?.translate('add') ?? 'Add',
          style: const TextStyle(color: Colors.white),
        ),
      ).animate().scale(delay: 300.ms),
    );
  }

  Widget _buildCostCard(BuildContext context, String title, double amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            amount.toStringAsFixed(0),
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionTile(SubscriptionItem sub, {bool isUpcoming = false}) {
    final color = sub.colorValue != null ? Color(sub.colorValue!) : const Color(0xFF7C3AED);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUpcoming 
              ? const Color(0xFFF59E0B).withOpacity(0.5) 
              : color.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.subscriptions, color: color),
        ),
        title: Text(
          sub.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: sub.isActive ? null : TextDecoration.lineThrough,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${sub.amount.toStringAsFixed(0)} ${sub.currency} / ${sub.cycle}',
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
            if (sub.isActive)
              Text(
                sub.isOverdue 
                    ? 'Overdue!' 
                    : sub.isDueSoon 
                        ? 'Due in ${sub.daysUntilDue} days'
                        : 'Next: ${sub.calculateNextDueDate().day}/${sub.calculateNextDueDate().month}',
                style: TextStyle(
                  fontSize: 12,
                  color: sub.isOverdue 
                      ? const Color(0xFFF43F5E) 
                      : sub.isDueSoon 
                          ? const Color(0xFFF59E0B)
                          : Colors.grey,
                ),
              ),
          ],
        ),
        trailing: Switch(
          value: sub.isActive,
          activeColor: color,
          onChanged: (value) {
            ref.read(subscriptionListProvider.notifier).toggleActive(sub);
          },
        ),
        onTap: () => _showEditDialog(sub),
      ),
    );
  }

  void _showAddDialog() {
    _showSubscriptionDialog(null);
  }

  void _showEditDialog(SubscriptionItem sub) {
    _showSubscriptionDialog(sub);
  }

  void _showSubscriptionDialog(SubscriptionItem? existing) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final amountController = TextEditingController(text: existing?.amount.toString() ?? '');
    String selectedCycle = existing?.cycle ?? 'monthly';
    String selectedCategory = existing?.category ?? 'Entertainment';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 24,
          left: 24,
          right: 24,
          top: 24,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? 'Add Subscription' : 'Edit Subscription',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    prefixIcon: Icon(Icons.subscriptions),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCycle,
                  decoration: const InputDecoration(
                    labelText: 'Billing Cycle',
                    prefixIcon: Icon(Icons.repeat),
                  ),
                  items: ['weekly', 'monthly', 'yearly']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c.capitalize())))
                      .toList(),
                  onChanged: (v) => setState(() => selectedCycle = v!),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (existing != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ref.read(subscriptionListProvider.notifier).deleteItem(existing);
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.delete, color: Colors.red),
                          label: const Text('Delete', style: TextStyle(color: Colors.red)),
                        ),
                      ),
                    if (existing != null) const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          final amount = double.tryParse(amountController.text) ?? 0;
                          if (nameController.text.isEmpty || amount <= 0) return;

                          if (existing != null) {
                            existing.name = nameController.text;
                            existing.amount = amount;
                            existing.cycle = selectedCycle;
                            existing.category = selectedCategory;
                            ref.read(subscriptionListProvider.notifier).updateItem(existing);
                          } else {
                            final newSub = SubscriptionItem(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              name: nameController.text,
                              amount: amount,
                              currency: 'EGP',
                              cycle: selectedCycle,
                              startDate: DateTime.now(),
                              category: selectedCategory,
                            );
                            ref.read(subscriptionListProvider.notifier).addItem(newSub);
                          }
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.save),
                        label: Text(existing == null ? 'Add' : 'Save'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDetectionDialog() {
    // TODO: Implement auto-detection from recurring expenses
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Auto-detection coming soon!')),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
