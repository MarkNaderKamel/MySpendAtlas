import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../models/expense_item.dart';
import '../../providers/expense_provider.dart';
import '../../services/settings_service.dart';
import '../../l10n/app_localizations.dart';
import '../../services/notification_service.dart';

class AddTransactionSheet extends ConsumerStatefulWidget {
  final ExpenseItem? item; // For editing
  const AddTransactionSheet({super.key, this.item});

  @override
  ConsumerState<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  
  // State
  late TransactionType _selectedType;
  late DateTime _selectedDate;
  late TextEditingController _amountCtrl;
  late TextEditingController _notesCtrl;
  late String _category;
  late String _currency;
  bool _isPaid = true;
  bool _isRecurring = false;
  String? _receiptImagePath;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Initialize from item or defaults
    _selectedType = (widget.item?.type == 'income') ? TransactionType.income : TransactionType.expense;
    _selectedDate = widget.item?.date ?? DateTime.now();
    _amountCtrl = TextEditingController(text: widget.item?.amount.toString() ?? '');
    _notesCtrl = TextEditingController(text: widget.item?.notes ?? '');
    // Default to 'Other' to avoid missing category issues
    _category = widget.item?.category ?? 'Other'; 
    // Use user's base currency setting if creating new item
    _currency = widget.item?.currency ?? ref.read(currencyProvider); 
    _isPaid = widget.item?.isPaid ?? true;
    _isRecurring = widget.item?.isRecurring ?? false;
    _receiptImagePath = widget.item?.receiptImagePath;
  }

  @override
  Widget build(BuildContext context) {
    // Determine which list to use based on type
    final isExpense = _selectedType == TransactionType.expense;
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = isExpense ? Colors.red : Colors.green;

    final expenseCats = ref.watch(expenseCategoriesProvider);
    final incomeCats = ref.watch(incomeCategoriesProvider);
    final currentList = isExpense ? expenseCats : incomeCats;
    
    // Safety check for category
    if (!currentList.contains(_category)) {
      if (currentList.contains('Other')) {
        _category = 'Other';
      } else if (currentList.isNotEmpty) {
        _category = currentList.first;
      }
    }

    final currencies = ['EGP', 'USD', 'EUR', 'SAR', 'AED', 'GBP', 'KWD'];

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 16,
        left: 16, 
        right: 16, 
        top: 16
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
                ),
              ),

              // Title
              Text(
                widget.item == null 
                    ? (AppLocalizations.of(context)?.translate('add_transaction_title') ?? 'Add New Transaction')
                    : (AppLocalizations.of(context)?.translate('edit_transaction_title') ?? 'Edit Transaction'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // Type Selector
              SegmentedButton<TransactionType>(
                segments: [
                  ButtonSegment(
                    value: TransactionType.income, 
                    label: Text(AppLocalizations.of(context)?.translate('income_type') ?? 'Income'), 
                    icon: const Icon(Icons.arrow_downward)
                  ),
                  ButtonSegment(
                    value: TransactionType.expense, 
                    label: Text(AppLocalizations.of(context)?.translate('expense_type') ?? 'Expense'), 
                    icon: const Icon(Icons.arrow_upward)
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: (Set<TransactionType> newSelection) {
                  setState(() {
                    _selectedType = newSelection.first;
                    // Reset category if switching types
                    _category = 'Other'; 
                  });
                },
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: WidgetStateProperty.all(BorderSide(color: activeColor.withOpacity(0.5))),
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return Colors.white;
                    }
                    return activeColor;
                  }),
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return activeColor;
                    }
                    return null;
                  }),
                ),
              ),
              const SizedBox(height: 24),

              // Amount and Currency
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: activeColor),
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)?.translate('amount_label') ?? 'Amount',
                        prefixIcon: const Icon(Icons.attach_money),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: activeColor, width: 2), borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (double.tryParse(val) == null) return 'Invalid number';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<String>(
                      value: currencies.contains(_currency) ? _currency : 'EGP',
                      items: currencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), 
                      onChanged: (val) => setState(() => _currency = val!),
                      decoration: InputDecoration(
                        labelText: 'Currency',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Category & Date
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: currentList.contains(_category) ? _category : (currentList.isNotEmpty ? currentList.first : null),
                      isExpanded: true,
                      items: currentList.map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) => setState(() => _category = v!),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)?.translate('category_label') ?? 'Category',
                      prefixIcon: const Icon(Icons.category_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context, 
                        initialDate: _selectedDate, 
                        firstDate: DateTime(2020), 
                        lastDate: DateTime(2030)
                      );
                      if (picked != null) setState(() => _selectedDate = picked);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)?.translate('date_label') ?? 'Date',
                        prefixIcon: const Icon(Icons.calendar_today),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(_selectedDate)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesCtrl,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)?.translate('notes_label') ?? 'Notes',
                prefixIcon: const Icon(Icons.notes),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Toggles
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: _isPaid, 
                      onChanged: (v) => setState(() => _isPaid = v),
                      activeColor: activeColor,
                    ),
                    Text(isExpense 
                      ? (AppLocalizations.of(context)?.translate('paid_expense_toggle') ?? 'Paid') 
                      : (AppLocalizations.of(context)?.translate('received_income_toggle') ?? 'Received')),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: _isRecurring, 
                      onChanged: (v) => setState(() => _isRecurring = v),
                      activeColor: activeColor,
                    ),
                    Text(AppLocalizations.of(context)?.translate('recurring_toggle') ?? 'Recurring'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Receipt Upload Section (Optional)
            Container(
              padding: const EdgeInsets.all(12),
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
                      Icon(Icons.receipt_long, color: Colors.grey[600], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(context)?.translate('attach_receipt') ?? 'Attach Receipt (Optional)',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_receiptImagePath != null) ...[
                    // Image Preview
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(_receiptImagePath!),
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => setState(() => _receiptImagePath = null),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    // Upload Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library, size: 18),
                            label: Text(AppLocalizations.of(context)?.translate('gallery') ?? 'Gallery'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt, size: 18),
                            label: Text(AppLocalizations.of(context)?.translate('camera') ?? 'Camera'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            FilledButton.icon(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: activeColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.check),
              label: Text(AppLocalizations.of(context)?.translate('save_button') ?? 'Save', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildSegment(String label, TransactionType type, Color color) {
    final isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedType = type;
            final isExpense = type == TransactionType.expense;
            final cats = ref.read(isExpense ? expenseCategoriesProvider : incomeCategoriesProvider);
            _category = cats.isNotEmpty ? cats.first : 'Other';
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? color : Colors.transparent),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        setState(() {
          _receiptImagePath = pickedFile.path;
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountCtrl.text);
    
    final newItem = ExpenseItem(
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      date: _selectedDate,
      category: _category,
      amount: amount,
      isPaid: _isPaid,
      notes: _notesCtrl.text,
      isRecurring: _isRecurring,
      currency: _currency,
      type: _selectedType == TransactionType.income ? 'income' : 'expense',
      receiptImagePath: _receiptImagePath,
    );

    if (widget.item == null) {
      ref.read(expenseListProvider.notifier).addItem(newItem);
    } else {
      ref.read(expenseListProvider.notifier).updateItem(newItem);
    }
    
    // Schedule Reminder if Unpaid Expense in Future
    if (!_isPaid && _selectedType == TransactionType.expense && _selectedDate.isAfter(DateTime.now())) {
      try {
        await ref.read(notificationServiceProvider).scheduleNotification(
          newItem.hashCode, // Use hashcode as ID
          AppLocalizations.of(context)?.translate('bill_reminder_title') ?? 'Bill Reminder', 
          (AppLocalizations.of(context)?.translate('bill_reminder_body') ?? 'You have a bill due').replaceFirst('{count}', '1'), // Simplified for single item
           _selectedDate.add(const Duration(hours: 9)), // 9 AM on due date
        );
      } catch (e) {
        debugPrint('Failed to schedule notification: $e');
      }
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_selectedType == TransactionType.income 
              ? (AppLocalizations.of(context)?.translate('income_added') ?? 'Income added successfully')
              : (AppLocalizations.of(context)?.translate('expense_added') ?? 'Expense added successfully')),
          backgroundColor: _selectedType == TransactionType.income ? Colors.green : Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }
}

enum TransactionType { income, expense }
