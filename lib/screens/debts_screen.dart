import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/debt_item.dart';
import '../providers/general_providers.dart';
import '../l10n/app_localizations.dart';
import '../services/universal_transaction_service.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/animated_widgets.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../services/gemini_service.dart';
import '../widgets/premium_buttons.dart';
import '../widgets/premium_dialog.dart';

class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debts = ref.watch(debtListProvider);
    final totalRemaining = debts.fold(0.0, (sum, e) => sum + e.remainingAmount);
    final totalOriginal = debts.fold(0.0, (sum, e) => sum + e.originalAmount);
    final totalPaid = totalOriginal - totalRemaining;
    final payoffProgress = totalOriginal > 0 ? totalPaid / totalOriginal : 0.0;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: CustomScrollView(
          slivers: [
            // Hero App Bar
            SliverAppBar.large(
              title: Text(AppLocalizations.of(context)?.translate('debts_title') ?? 'Debts'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.psychology, color: Colors.white),
                  tooltip: 'AI Debt Advisor',
                  onPressed: () => _showAiDebtAdvice(context, ref, debts),
                ),
              ],
              expandedHeight: 220,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).colorScheme.error,
                        Theme.of(context).colorScheme.tertiary,
                      ],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 60),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.money_off_csred_rounded, size: 28, color: Colors.white.withOpacity(0.9)),
                              const SizedBox(width: 8),
                              Text(AppLocalizations.of(context)?.translate('total_remaining') ?? 'Total Remaining', style: const TextStyle(color: Colors.white70)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          AnimatedCounter(
                            value: totalRemaining,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            duration: const Duration(milliseconds: 1500),
                          ),
                          const SizedBox(height: 16),
                          // Progress to payoff
                          Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(AppLocalizations.of(context)?.translate('payoff_progress') ?? 'Payoff Progress', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                                  Text(
                                    '${(payoffProgress * 100).toStringAsFixed(0)}%',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: payoffProgress),
                                  duration: const Duration(milliseconds: 1200),
                                  builder: (context, value, _) => LinearProgressIndicator(
                                    value: value,
                                    backgroundColor: Colors.white.withOpacity(0.3),
                                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                                    minHeight: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            // Summary Stats
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(context, AppLocalizations.of(context)?.translate('original_amount') ?? 'Original', totalOriginal, Colors.grey),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(context, AppLocalizations.of(context)?.translate('paid_amount') ?? 'Paid', totalPaid, Colors.green),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(context, AppLocalizations.of(context)?.translate('remaining_amount') ?? 'Remaining', totalRemaining, Colors.red),
                    ),
                  ],
                ).animate().fadeIn().slideY(begin: 0.1),
              ),
            ),
            
            // List
            debts.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateWidget(
                    message: AppLocalizations.of(context)?.translate('no_debts') ?? 'No Debts',
                    icon: Icons.money_off,
                    actionLabel: AppLocalizations.of(context)?.translate('add_debt_button') ?? 'Add Debt',
                    onAction: () => _showDialog(context, ref, null),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final debt = debts[index];
                        final isOverdue = debt.dueDate.isBefore(DateTime.now()) && debt.remainingAmount > 0;
                        final isPaid = debt.remainingAmount == 0;
                        final progress = debt.originalAmount > 0 
                            ? (debt.amountPaid / debt.originalAmount).clamp(0.0, 1.0) 
                            : 0.0;
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isPaid 
                                  ? Colors.green.withOpacity(0.3) 
                                  : isOverdue 
                                      ? Colors.red.withOpacity(0.3) 
                                      : colorScheme.outlineVariant.withOpacity(0.3),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: colorScheme.shadow.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: InkWell(
                            onTap: () => _showDialog(context, ref, debt),
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: isPaid
                                              ? Colors.green.withOpacity(0.1)
                                              : isOverdue 
                                                  ? Colors.red.withOpacity(0.1) 
                                                  : Colors.orange.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          isPaid ? Icons.check_circle : Icons.money_off,
                                          color: isPaid ? Colors.green : isOverdue ? Colors.red : Colors.orange,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(debt.reason, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                            const SizedBox(height: 4),
                                            Text(debt.creditor, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            debt.remainingAmount.toStringAsFixed(0),
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18,
                                              color: isPaid ? Colors.green : Colors.red,
                                            ),
                                          ),
                                          if (isOverdue)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.red,
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Text(AppLocalizations.of(context)?.translate('overdue') ?? 'Overdue', style: const TextStyle(color: Colors.white, fontSize: 10)),
                                            ),
                                          if (isPaid)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.green,
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Text(AppLocalizations.of(context)?.translate('paid_status') ?? 'Paid', style: const TextStyle(color: Colors.white, fontSize: 10)),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  // Progress bar
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AnimatedGradientProgress(
                                          progress: progress,
                                          height: 8,
                                          colors: isPaid 
                                              ? [Colors.green, Colors.teal]
                                              : [Colors.orange, Colors.red],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '${(progress * 100).toStringAsFixed(0)}%',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isPaid ? Colors.green : Colors.orange,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.calendar_today, size: 14, color: Colors.grey[500]),
                                          const SizedBox(width: 4),
                                            Text(
                                              '${AppLocalizations.of(context)?.translate('due_date_label') ?? 'Due'}: ${DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(debt.dueDate)}',
                                              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                                            ),
                                        ],
                                      ),
                                      Text(
                                        '${debt.amountPaid.toStringAsFixed(0)} / ${debt.originalAmount.toStringAsFixed(0)}',
                                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ).animate(delay: (index * 100).ms).fadeIn().slideX(begin: 0.1);
                      },
                      childCount: debts.length,
                    ),
                  ),
                ),
            
            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
      floatingActionButton: GradientFloatingActionButton(
        onPressed: () => _showDialog(context, ref, null),
        icon: const Icon(Icons.add),
        label: AppLocalizations.of(context)?.translate('add_debt') ?? 'Add Debt',
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, double value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: color)),
          const SizedBox(height: 4),
          AnimatedCounter(
            value: value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  void _showDialog(BuildContext context, WidgetRef ref, DebtItem? debt) {
    final creditorCtrl = TextEditingController(text: debt?.creditor ?? '');
    final reasonCtrl = TextEditingController(text: debt?.reason ?? '');
    final originalCtrl = TextEditingController(text: debt?.originalAmount.toString() ?? '');
    final paidCtrl = TextEditingController(text: debt?.amountPaid.toString() ?? '0');
    final interestCtrl = TextEditingController(text: debt?.interestRate.toString() ?? '0.0');
    DateTime selectedDate = debt?.dueDate ?? DateTime.now().add(const Duration(days: 30));
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(debt == null ? (AppLocalizations.of(context)?.translate('add_debt_title') ?? 'Add New Debt') : (AppLocalizations.of(context)?.translate('edit_debt_title') ?? 'Edit Debt')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: creditorCtrl,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('creditor_label') ?? 'Creditor',
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonCtrl,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('reason_label') ?? 'Reason',
                    prefixIcon: const Icon(Icons.description),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: originalCtrl,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('original_amount') ?? 'Original Amount',
                    prefixIcon: const Icon(Icons.attach_money),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: interestCtrl, 
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('interest_rate') ?? 'Annual Interest %',
                    prefixIcon: const Icon(Icons.percent),
                    hintText: AppLocalizations.of(context)?.translate('extra_payment_hint') ?? 'Example: 5.0',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                    controller: paidCtrl,
                    decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)?.translate('paid_amount') ?? 'Paid Amount',
                        prefixIcon: const Icon(Icons.payment)),
                    keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: Text(AppLocalizations.of(context)?.translate('due_date_label') ?? 'Due Date'),
                  subtitle: Text(DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(selectedDate)),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                      locale: Localizations.localeOf(context),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel')),
            if (debt != null)
              TextButton(
                onPressed: () async {
                  HapticFeedback.mediumImpact();
                  final paymentCtrl = TextEditingController();
                  final paymentMade = await showDialog<double>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: Text(AppLocalizations.of(context)?.translate('record_payment') ?? 'Record Payment'),
                      content: TextField(
                        controller: paymentCtrl,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)?.translate('payment_amount_label') ?? 'Payment Amount',
                          prefixIcon: const Icon(Icons.payment),
                        ),
                        keyboardType: TextInputType.number,
                        autofocus: true,
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c), child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel')),
                        FilledButton(
                          onPressed: () => Navigator.pop(c, double.tryParse(paymentCtrl.text)),
                          child: Text(AppLocalizations.of(context)?.translate('confirm') ?? 'Confirm'),
                        ),
                      ],
                    ),
                  );

                  if (paymentMade != null && paymentMade > 0) {
                    debt.amountPaid += paymentMade;
                    if (debt.amountPaid >= debt.originalAmount) {
                      debt.status = 'Paid';
                    }
                    await ref.read(debtListProvider.notifier).updateItem(debt);
                    ref.read(universalTransactionServiceProvider).logDebtPayment(debt, paymentMade);
                    
                    if (context.mounted) {
                      Navigator.pop(context);
                      HapticFeedback.lightImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(AppLocalizations.of(context)?.translate('payment_success') ?? 'Payment Recorded')),
                      );
                    }
                  }
                },
                style: TextButton.styleFrom(foregroundColor: Colors.green),
                child: Text(AppLocalizations.of(context)?.translate('record_payment') ?? 'Record Payment'),
              ),
            if (debt != null) 
              TextButton(
                onPressed: () {
                   ref.read(debtListProvider.notifier).deleteItem(debt);
                   Navigator.pop(context);
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: Text(AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
              ),
            FilledButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                final newDebt = DebtItem(
                  id: debt?.id ?? DateTime.now().toString(),
                  creditor: creditorCtrl.text,
                  reason: reasonCtrl.text,
                  originalAmount: double.tryParse(originalCtrl.text) ?? 0.0,
                  amountPaid: double.tryParse(paidCtrl.text) ?? 0.0,
                  dueDate: selectedDate,
                  status: 'Active',
                  interestRate: double.tryParse(interestCtrl.text) ?? 0.0,
                );
                
                if (debt == null) {
                  ref.read(debtListProvider.notifier).addItem(newDebt);
                } else {
                  ref.read(debtListProvider.notifier).updateItem(newDebt);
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

  void _showAiDebtAdvice(BuildContext context, WidgetRef ref, List<DebtItem> debts) async {
    if (debts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add debts to get AI advice.')));
      return;
    }

    // Show loading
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
              Text('Consulting AI Debt Expert...'),
            ],
          ),
        ),
      ),
    );

    // Call API
    final advice = await ref.read(geminiServiceProvider).getDebtStrategyAdvice(debts, 'USD'); // Dynamic currency later

    if (context.mounted) {
      Navigator.pop(context); // Close loading
      _showAdviceResult(context, advice, 'AI Debt Strategy');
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
                  controller: controller, // Enables scroll inside bottom sheet
                  child: MarkdownBody(data: advice),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
