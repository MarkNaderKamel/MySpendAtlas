import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/investment_asset.dart';
import '../../providers/general_providers.dart';
import '../../l10n/app_localizations.dart';

class AddInvestmentSheet extends ConsumerStatefulWidget {
  final InvestmentAsset? item; // For editing
  const AddInvestmentSheet({super.key, this.item});

  @override
  ConsumerState<AddInvestmentSheet> createState() => _AddInvestmentSheetState();
}

class _AddInvestmentSheetState extends ConsumerState<AddInvestmentSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _platformCtrl;
  late TextEditingController _quantityCtrl;
  late TextEditingController _initialValueCtrl;
  late TextEditingController _currentValueCtrl;
  late String _type;
  late String _currency;

  final List<String> _types = ['Stock', 'Crypto', 'Gold', 'Real Estate', 'Bond', 'Mutual Fund', 'Other'];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.item?.name ?? '');
    _platformCtrl = TextEditingController(text: widget.item?.platform ?? '');
    _quantityCtrl = TextEditingController(text: widget.item?.quantity.toString() ?? '1');
    
    // Calculate totals for display if item exists, otherwise empty
    double initialTotal = 0;
    double currentTotal = 0;
    
    if (widget.item != null) {
      initialTotal = widget.item!.quantity * widget.item!.unitPriceAtPurchase;
      currentTotal = widget.item!.quantity * widget.item!.currentPrice;
    }

    _initialValueCtrl = TextEditingController(text: widget.item != null ? initialTotal.toString() : '');
    _currentValueCtrl = TextEditingController(text: widget.item != null ? currentTotal.toString() : '');
    
    _type = widget.item?.type ?? 'Stock';
    _currency = widget.item?.currency ?? 'USD';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 16,
        left: 16, 
        right: 16, 
        top: 16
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
               // Header handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
                ),
              ),

              Text(
                widget.item == null 
                  ? (l10n?.translate('add_investment_title') ?? 'Add Investment')
                  : (l10n?.translate('edit_investment_title') ?? 'Edit Investment'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // Name & Type
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _nameCtrl,
                      decoration: InputDecoration(
                        labelText: l10n?.translate('asset_name') ?? 'Asset Name',
                        prefixIcon: const Icon(Icons.label_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                      child: DropdownButtonFormField<String>(
                        value: _type,
                        decoration: InputDecoration(
                          labelText: l10n?.translate('item_type') ?? 'Type',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                        ),
                      items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13)))).toList(),
                      onChanged: (v) => setState(() => _type = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Platform & Quantity
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _platformCtrl,
                      decoration: InputDecoration(
                        labelText: l10n?.translate('platform_wallet') ?? 'Platform/Wallet',
                        prefixIcon: const Icon(Icons.wallet),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _quantityCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n?.translate('quantity') ?? 'Quantity',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (double.tryParse(v ?? '') ?? 0) <= 0 ? 'Invalid' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Values (Total Purchase & Current)
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _initialValueCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n?.translate('purchased_value') ?? 'Purchased Value (Total)',
                         helperText: l10n?.translate('purchased_hint') ?? 'How much did you pay?',
                        prefixIcon: const Icon(Icons.history),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (double.tryParse(v ?? '') ?? 0) <= 0 ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _currentValueCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                         labelText: l10n?.translate('current_value') ?? 'Current Value (Total)',
                         helperText: l10n?.translate('current_hint') ?? 'How much is it worth now?',
                        prefixIcon: const Icon(Icons.show_chart),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (double.tryParse(v ?? '') ?? 0) <= 0 ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Currency
               DropdownButtonFormField<String>(
                value: _currency,
                decoration: InputDecoration(
                  labelText: l10n?.translate('base_currency') ?? 'Currency',
                  prefixIcon: const Icon(Icons.attach_money),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: ['USD', 'SAR', 'EUR', 'GBP', 'AED', 'EGP'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _currency = v!),
              ),

              const SizedBox(height: 32),

              // Save Button
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(l10n?.translate('save_investment') ?? 'Save Investment', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              
              if (widget.item != null) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () {
                     ref.read(investmentListProvider.notifier).deleteItem(widget.item!);
                       Navigator.pop(context);
                       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)?.translate('investment_deleted') ?? 'Investment Deleted Successfully')));
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: Text(l10n?.translate('delete_investment') ?? 'Delete Investment', style: const TextStyle(color: Colors.red)),
                )
              ]
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final totalInitial = double.parse(_initialValueCtrl.text);
    final totalCurrent = double.parse(_currentValueCtrl.text);
    final qty = double.tryParse(_quantityCtrl.text) ?? 1;

    // Calculate Unit Prices
    final unitPrice = totalInitial / qty;
    final currentUnitPrice = totalCurrent / qty;

    final newItem = InvestmentAsset(
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameCtrl.text,
      type: _type,
      quantity: qty,
      unitPriceAtPurchase: unitPrice,
      currentPrice: currentUnitPrice,
      purchaseDate: widget.item?.purchaseDate ?? DateTime.now(),
      platform: _platformCtrl.text,
      currency: _currency,
      exchangeRate: widget.item?.exchangeRate ?? 1.0, 
    );

    if (widget.item == null) {
      ref.read(investmentListProvider.notifier).addItem(newItem);
    } else {
      ref.read(investmentListProvider.notifier).updateItem(newItem);
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)?.translate('investment_saved') ?? 'Investment Saved Successfully')));
  }
}
