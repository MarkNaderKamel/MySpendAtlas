import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart'; // For PdfGoogleFonts
import 'package:intl/intl.dart' as intl;
import '../models/expense_item.dart';
import '../l10n/app_localizations.dart'; // import
// import

class ReportService {
  Future<Uint8List> generateReport(List<ExpenseItem> transactions, DateTime start, DateTime end, AppLocalizations? l10n) async {
    final pdf = pw.Document();
    
    // Calculate summaries by currency
    // Note: transactions are already filtered by the caller for the correct period.
    
    final Map<String, double> incomeMap = {};
    final Map<String, double> expenseMap = {};

    for (var t in transactions) {
      if (t.type == 'income') {
        incomeMap[t.currency] = (incomeMap[t.currency] ?? 0) + t.amount;
      } else {
        expenseMap[t.currency] = (expenseMap[t.currency] ?? 0) + t.amount;
      }
    }

    // Load Arabic-supporting font
    final font = await PdfGoogleFonts.cairoRegular();
    final fontBold = await PdfGoogleFonts.cairoBold();

    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl, // Correct RTL for Arabic
        header: (context) => _buildHeader(start, end, l10n),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 10),
          child: pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
        ),
        build: (pw.Context context) {
          return [
            pw.SizedBox(height: 10),
            _buildSummarySection(incomeMap, expenseMap, l10n),
            pw.SizedBox(height: 20),
            pw.Text(l10n?.translate('transaction_log') ?? 'Transaction Log', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, font: fontBold), textDirection: pw.TextDirection.rtl),
            pw.SizedBox(height: 10),
            _buildTransactionTable(transactions, l10n, font, fontBold),
          ];
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildHeader(DateTime start, DateTime end, AppLocalizations? l10n) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(l10n?.translate('pdf_financial_report') ?? 'Financial Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900), textDirection: pw.TextDirection.rtl),
        pw.Text('My Spend Atlas', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey), textDirection: pw.TextDirection.rtl),
        pw.SizedBox(height: 10),
        pw.Text('${l10n?.translate('pdf_period') ?? 'Period'}: ${intl.DateFormat('yyyy-MM-dd').format(start)} - ${intl.DateFormat('yyyy-MM-dd').format(end)}', textDirection: pw.TextDirection.rtl),
        pw.Divider(),
      ],
    );
  }

  pw.Widget _buildSummarySection(Map<String, double> incomeMap, Map<String, double> expenseMap, AppLocalizations? l10n) {
    // We will show Income and Expense summaries. 
    // Net is tricky with mixed currencies, so we might just show Income and Expense breakdown.
    
    // Get all unique currencies
    final allCurrencies = {...incomeMap.keys, ...expenseMap.keys}.toList();
    if (allCurrencies.isEmpty) {
       return pw.Text("No data for this period", textDirection: pw.TextDirection.rtl);
    }

    return pw.Column(
      children: allCurrencies.map((currency) {
        final inc = incomeMap[currency] ?? 0;
        final exp = expenseMap[currency] ?? 0;
        final net = inc - exp;
        
        return pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 10),
          child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _buildSummaryCard(l10n?.translate('pdf_income') ?? 'Income', inc, PdfColors.green, currency),
            _buildSummaryCard(l10n?.translate('pdf_expense') ?? 'Expense', exp, PdfColors.red, currency),
            _buildSummaryCard(l10n?.translate('pdf_net') ?? 'Net', net, net >= 0 ? PdfColors.blue : PdfColors.orange, currency),
          ],
        ));
      }).toList()
    );
  }

  pw.Widget _buildSummaryCard(String title, double value, PdfColor color, String currency) {
    return pw.Container(
      width: 150, // Fixed width for consistency
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: color),
        borderRadius: pw.BorderRadius.circular(8),
        color: PdfColors.white,
      ),
      child: pw.Column(
        children: [
          pw.Text(title, style: pw.TextStyle(color: color, fontSize: 14, fontWeight: pw.FontWeight.bold), textDirection: pw.TextDirection.rtl),
          pw.SizedBox(height: 4),
          pw.Text('${value.toStringAsFixed(2)} $currency', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, color: PdfColors.black), textDirection: pw.TextDirection.rtl),
        ],
      ),
    );
  }

  pw.Widget _buildTransactionTable(List<ExpenseItem> transactions, AppLocalizations? l10n, pw.Font font, pw.Font fontBold) {
    // Sort by date desc
    transactions.sort((a, b) => b.date.compareTo(a.date));
    
    // Show all transactions (MultiPage handles pagination automatically)
    final items = transactions;

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: const pw.FlexColumnWidth(2), // Date
        1: const pw.FlexColumnWidth(3), // Category
        2: const pw.FlexColumnWidth(4), // Desc
        3: const pw.FlexColumnWidth(2), // Amount
        4: const pw.FlexColumnWidth(2), // Type
      },
      children: [
        // Header
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.blue700),
          children: [
            l10n?.translate('pdf_date') ?? 'Date',
            l10n?.translate('pdf_category') ?? 'Category',
            l10n?.translate('pdf_desc') ?? 'Description',
            l10n?.translate('pdf_amount') ?? 'Amount',
            l10n?.translate('pdf_type') ?? 'Type'
          ].map((t) => pw.Padding(
            padding: const pw.EdgeInsets.all(6),
            child: pw.Text(t, style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, font: fontBold), textDirection: pw.TextDirection.rtl)
          )).toList()
        ),
        // Rows
        ...items.map((item) {
           final isExpense = item.type == 'expense';
           return pw.TableRow(
             decoration: pw.BoxDecoration(color: items.indexOf(item) % 2 == 0 ? PdfColors.white : PdfColors.grey100),
             children: [
               pw.Text(intl.DateFormat('yyyy-MM-dd').format(item.date), style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
               pw.Text(item.category, style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
               pw.Text(item.notes ?? '', style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
               pw.Text('${item.amount.toStringAsFixed(2)} ${item.currency}', style: pw.TextStyle(font: font, color: isExpense ? PdfColors.red900 : PdfColors.green900), textDirection: pw.TextDirection.rtl),
               pw.Text(item.type == 'income' 
                  ? (l10n?.translate('income_type') ?? 'Income') 
                  : (l10n?.translate('expense_type') ?? 'Expense'),
                  style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl
               ),
             ].map((w) => pw.Padding(padding: const pw.EdgeInsets.all(6), child: w)).toList()
           );
        })
      ]
    );
  }
}
