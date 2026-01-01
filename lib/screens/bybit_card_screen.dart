import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/bybit_transaction.dart';
import '../providers/bybit_provider.dart';
import '../utils/app_theme.dart';
import '../l10n/app_localizations.dart';

class BybitCardScreen extends ConsumerStatefulWidget {
  const BybitCardScreen({super.key});

  @override
  ConsumerState<BybitCardScreen> createState() => _BybitCardScreenState();
}

class _BybitCardScreenState extends ConsumerState<BybitCardScreen> {
  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(bybitTransactionListProvider);
    final myBalance = ref.watch(myBybitBalanceProvider);
    final friendsOwe = ref.watch(friendsOweBybitProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Group transactions by month
    final Map<String, List<BybitTransaction>> groupedByMonth = {};
    for (final t in transactions) {
      final monthKey = DateFormat('MMMM yyyy').format(t.date);
      groupedByMonth.putIfAbsent(monthKey, () => []).add(t);
    }

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true, 
        child: CustomScrollView(
          slivers: [
            // Gradient Header
            SliverAppBar.medium(
              title: Text(AppLocalizations.of(context)?.translate('bybit_card') ?? 'Bybit Card', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFF7931A), Color(0xFFFFD700)], // Bitcoin/Bybit colors
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.info_outline, color: Colors.white),
                  onPressed: () => _showInfoDialog(context),
                ),
              ],
            ),

            // Summary Cards
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // My Balance Card
                    _buildBalanceCard(
                      context,
                      'My Card Expenses',
                      myBalance,
                      'Unreimbursed amount spent from your card',
                      Icons.credit_card,
                      Colors.orange,
                    ).animate().fadeIn().slideY(begin: -0.1),

                    const SizedBox(height: 12),

                    // Friends Owe Summary
                    if (friendsOwe.isNotEmpty)
                      _buildFriendsOweCard(context, friendsOwe)
                          .animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                  ],
                ),
              ),
            ),

            // Transactions by Month
            ...groupedByMonth.entries.map((entry) {
              final monthTotal = entry.value.fold(0.0, (sum, t) => sum + t.amount);
              return SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            entry.key,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '\$${monthTotal.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final transaction = entry.value[index];
                        return _buildTransactionTile(context, transaction)
                            .animate(delay: (index * 50).ms).fadeIn().slideX(begin: 0.05);
                      },
                      childCount: entry.value.length,
                    ),
                  ),
                ],
              );
            }),

            // Empty State
            if (transactions.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.credit_card_off, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(context)?.translate('no_transactions_yet') ?? 'No transactions yet',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add your first Bybit card transaction',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTransactionSheet(context),
        backgroundColor: const Color(0xFFF7931A),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Transaction', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context, String title, double amount, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildFriendsOweCard(BuildContext context, Map<String, double> friendsOwe) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.people, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              const Text('Friends Owe You', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(),
          ...friendsOwe.entries.map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(e.key),
                Text(
                  '\$${e.value.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(BuildContext context, BybitTransaction transaction) {
    final paidByMe = transaction.paidBy == 'me';
    final color = paidByMe ? Colors.orange : Colors.green;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(
            paidByMe ? Icons.arrow_upward : Icons.arrow_downward,
            color: color,
            size: 20,
          ),
        ),
        title: Text(transaction.description, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Row(
          children: [
            Text(
              DateFormat('MMM d').format(transaction.date),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                paidByMe ? 'I paid' : '${transaction.friendName} paid',
                style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
              ),
            ),
            if (paidByMe && transaction.isReimbursed) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Reimbursed',
                  style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${transaction.amount.toStringAsFixed(2)}',
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
            Text(
              transaction.currency,
              style: TextStyle(fontSize: 10, color: Colors.grey[500]),
            ),
          ],
        ),
        onTap: () => _showTransactionOptions(context, transaction),
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info, color: Colors.orange),
            SizedBox(width: 8),
            Text('How it works'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• Track purchases made with your Bybit card'),
            SizedBox(height: 8),
            Text('• If YOU pay: Amount is tracked as your expense'),
            SizedBox(height: 8),
            Text('• If FRIEND pays: They reimburse you, no expense for you'),
            SizedBox(height: 8),
            Text('• Mark transactions as "Reimbursed" when friends pay you back'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showTransactionOptions(BuildContext context, BybitTransaction transaction) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).padding.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (transaction.screenshotPath != null)
              ListTile(
                leading: const Icon(Icons.image, color: Colors.purple),
                title: const Text('View Payment Proof'),
                onTap: () {
                  Navigator.pop(context);
                  _showScreenshotDialog(context, transaction.screenshotPath!);
                },
              ),
            if (transaction.paidBy == 'me' && !transaction.isReimbursed)
              ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: const Text('Mark as Reimbursed'),
                onTap: () {
                  ref.read(bybitTransactionListProvider.notifier)
                      .markReimbursed(transaction.id, true);
                  Navigator.pop(context);
                },
              ),
            if (transaction.paidBy == 'me' && transaction.isReimbursed)
              ListTile(
                leading: const Icon(Icons.undo, color: Colors.orange),
                title: const Text('Mark as Not Reimbursed'),
                onTap: () {
                  ref.read(bybitTransactionListProvider.notifier)
                      .markReimbursed(transaction.id, false);
                  Navigator.pop(context);
                },
              ),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _showAddTransactionSheet(context, existingItem: transaction);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete'),
              onTap: () {
                ref.read(bybitTransactionListProvider.notifier).deleteItem(transaction);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showScreenshotDialog(BuildContext context, String path) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFF7931A), Color(0xFFFFD700)],
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long, color: Colors.white),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Payment Proof',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Image.file(
              File(path),
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddTransactionSheet(BuildContext context, {BybitTransaction? existingItem}) {
    final descController = TextEditingController(text: existingItem?.description ?? '');
    final amountController = TextEditingController(text: existingItem?.amount.toString() ?? '');
    final friendController = TextEditingController(text: existingItem?.friendName ?? '');
    final notesController = TextEditingController(text: existingItem?.notes ?? '');
    
    String paidBy = existingItem?.paidBy ?? 'me';
    String currency = existingItem?.currency ?? 'USD';
    DateTime selectedDate = existingItem?.date ?? DateTime.now();
    String? screenshotPath = existingItem?.screenshotPath;
    final ImagePicker imagePicker = ImagePicker();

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
            child: SingleChildScrollView(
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
                    existingItem == null ? 'Add Transaction' : 'Edit Transaction',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Who Paid Selector
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('I Paid'),
                          selected: paidBy == 'me',
                          onSelected: (selected) {
                            if (selected) setSheetState(() => paidBy = 'me');
                          },
                          selectedColor: Colors.orange.withOpacity(0.2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Friend Paid'),
                          selected: paidBy == 'friend',
                          onSelected: (selected) {
                            if (selected) setSheetState(() => paidBy = 'friend');
                          },
                          selectedColor: Colors.green.withOpacity(0.2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Friend Name (if friend paid)
                  if (paidBy == 'friend')
                    TextField(
                      controller: friendController,
                      decoration: InputDecoration(
                        labelText: 'Friend\'s Name',
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  if (paidBy == 'friend') const SizedBox(height: 16),

                  // Description
                  TextField(
                    controller: descController,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      prefixIcon: const Icon(Icons.description),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Amount and Currency
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: amountController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Amount',
                            prefixIcon: const Icon(Icons.attach_money),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: currency,
                          items: ['USD', 'EUR', 'EGP', 'USDT']
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (val) => setSheetState(() => currency = val!),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Date Picker
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) setSheetState(() => selectedDate = picked);
                    },
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Date',
                        prefixIcon: const Icon(Icons.calendar_today),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(DateFormat.yMMMd().format(selectedDate)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Notes
                  TextField(
                    controller: notesController,
                    decoration: InputDecoration(
                      labelText: 'Notes (optional)',
                      prefixIcon: const Icon(Icons.notes),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Payment Screenshot
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.receipt_long, color: Colors.orange.shade600, size: 20),
                            const SizedBox(width: 8),
                            const Text('Payment Proof', style: TextStyle(fontWeight: FontWeight.bold)),
                            const Spacer(),
                            if (screenshotPath != null)
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                onPressed: () => setSheetState(() => screenshotPath = null),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (screenshotPath != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(screenshotPath!),
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final XFile? image = await imagePicker.pickImage(
                                      source: ImageSource.camera,
                                      imageQuality: 80,
                                    );
                                    if (image != null) {
                                      setSheetState(() => screenshotPath = image.path);
                                    }
                                  },
                                  icon: const Icon(Icons.camera_alt, size: 18),
                                  label: const Text('Camera'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final XFile? image = await imagePicker.pickImage(
                                      source: ImageSource.gallery,
                                      imageQuality: 80,
                                    );
                                    if (image != null) {
                                      setSheetState(() => screenshotPath = image.path);
                                    }
                                  },
                                  icon: const Icon(Icons.photo_library, size: 18),
                                  label: const Text('Gallery'),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  FilledButton.icon(
                    onPressed: () {
                      final amount = double.tryParse(amountController.text) ?? 0;
                      if (descController.text.isEmpty || amount <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please fill required fields')),
                        );
                        return;
                      }

                      final newItem = BybitTransaction(
                        id: existingItem?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
                        date: selectedDate,
                        amount: amount,
                        description: descController.text,
                        paidBy: paidBy,
                        currency: currency,
                        friendName: paidBy == 'friend' ? friendController.text : null,
                        notes: notesController.text.isEmpty ? null : notesController.text,
                        isReimbursed: existingItem?.isReimbursed ?? false,
                        screenshotPath: screenshotPath,
                      );

                      if (existingItem == null) {
                        ref.read(bybitTransactionListProvider.notifier).addItem(newItem);
                      } else {
                        ref.read(bybitTransactionListProvider.notifier).updateItem(newItem);
                      }

                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.save),
                    label: const Text('Save'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFF7931A),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
