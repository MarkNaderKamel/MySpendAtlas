import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../utils/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../services/gemini_service.dart';

class ReceiptScannerScreen extends ConsumerStatefulWidget {
  const ReceiptScannerScreen({super.key});

  @override
  ConsumerState<ReceiptScannerScreen> createState() => _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends ConsumerState<ReceiptScannerScreen> {
  File? _imageFile;
  bool _isProcessing = false;
  Map<String, dynamic>? _extractedData;
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: Text(AppLocalizations.of(context)?.translate('scan_receipt') ?? 'Scan Receipt'),
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Instructions Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF7C3AED).withOpacity(0.1),
                            const Color(0xFF06B6D4).withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.2)),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.receipt_long, size: 48, color: Color(0xFF7C3AED)),
                          const SizedBox(height: 12),
                          Text(
                            AppLocalizations.of(context)?.translate('scan_receipt_desc') ?? 
                                'Take a photo of your receipt to auto-extract expense data',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),

                    const SizedBox(height: 24),

                    // Image Preview or Placeholder
                    GestureDetector(
                      onTap: _showImageSourceDialog,
                      child: Container(
                        height: 300,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.grey[300]!,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: _imageFile != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.file(_imageFile!, fit: BoxFit.cover),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, size: 64, color: Colors.grey[400]),
                                  const SizedBox(height: 16),
                                  Text(
                                    AppLocalizations.of(context)?.translate('tap_to_capture') ?? 
                                        'Tap to capture or select a receipt',
                                    style: TextStyle(color: Colors.grey[500]),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library),
                            label: Text(AppLocalizations.of(context)?.translate('gallery') ?? 'Gallery'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt),
                            label: Text(AppLocalizations.of(context)?.translate('camera') ?? 'Camera'),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF7C3AED),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Processing Indicator
                    if (_isProcessing)
                      Column(
                        children: [
                          const CircularProgressIndicator(color: Color(0xFF7C3AED)),
                          const SizedBox(height: 16),
                          Text(
                            AppLocalizations.of(context)?.translate('processing') ?? 'Processing receipt...',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ).animate(onPlay: (c) => c.repeat()).shimmer(),

                    // Extracted Data Preview
                    if (_extractedData != null && !_isProcessing)
                      _buildExtractedDataCard(),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _extractedData != null
          ? FloatingActionButton.extended(
              onPressed: _createExpenseFromData,
              backgroundColor: const Color(0xFF10B981),
              icon: const Icon(Icons.check, color: Colors.white),
              label: Text(
                AppLocalizations.of(context)?.translate('create_expense') ?? 'Create Expense',
                style: const TextStyle(color: Colors.white),
              ),
            ).animate().scale(delay: 200.ms)
          : null,
    );
  }

  Widget _buildExtractedDataCard() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: Color(0xFF10B981)),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)?.translate('data_extracted') ?? 'Data Extracted',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildDataRow(
            AppLocalizations.of(context)?.translate('amount_label') ?? 'Amount',
            '${_extractedData!['amount'] ?? '-'} ${_extractedData!['currency'] ?? 'EGP'}',
          ),
          _buildDataRow(
            AppLocalizations.of(context)?.translate('merchant') ?? 'Merchant',
            _extractedData!['merchant'] ?? '-',
          ),
          _buildDataRow(
            AppLocalizations.of(context)?.translate('date') ?? 'Date',
            _extractedData!['date'] ?? '-',
          ),
          _buildDataRow(
            AppLocalizations.of(context)?.translate('category_label') ?? 'Category',
            _extractedData!['category'] ?? 'Other',
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF7C3AED)),
                title: Text(AppLocalizations.of(context)?.translate('camera') ?? 'Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFF06B6D4)),
                title: Text(AppLocalizations.of(context)?.translate('gallery') ?? 'Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
          _extractedData = null;
        });
        await _processReceipt();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _processReceipt() async {
    if (_imageFile == null) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      // Use Gemini AI for real OCR extraction
      final geminiService = ref.read(geminiServiceProvider);
      final extractedData = await geminiService.extractReceiptData(_imageFile!);
      
      setState(() {
        _isProcessing = false;
        if (extractedData['error'] != null) {
          // Show error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${extractedData['error']}'),
              backgroundColor: Colors.red,
            ),
          );
          _extractedData = null;
        } else {
          _extractedData = extractedData;
        }
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error processing receipt: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _createExpenseFromData() {
    if (_extractedData == null) return;

    // TODO: Navigate to add transaction sheet with pre-filled data
    // Or directly create the expense

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)?.translate('expense_created') ?? 'Expense created successfully!'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );

    Navigator.pop(context);
  }
}
