import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart'; // For sharing/printing directly
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';

class ExportService {
  final Ref ref;

  ExportService(this.ref);

  Future<void> generateAndShareMonthlyReport(DateTime month) async {
    final pdf = pw.Document();
    final allExpenses = ref.read(expenseListProvider);
    
    // Filter expenses for the selected month
    var monthExpenses = allExpenses.where((e) => e.date.year == month.year && e.date.month == month.month).toList();
    
    // Sort by date (newest first)
    monthExpenses.sort((a, b) => b.date.compareTo(a.date));
    
    // If no expenses for selected month, show message but still generate report
    final bool hasData = monthExpenses.isNotEmpty;
    
    // Group totals by currency (only expenses, not income)
    final Map<String, double> expenseTotalsByCurrency = {};
    final Map<String, double> incomeTotalsByCurrency = {};
    
    for (var e in monthExpenses) {
      if (e.type == 'income') {
        incomeTotalsByCurrency[e.currency] = (incomeTotalsByCurrency[e.currency] ?? 0) + e.amount;
      } else {
        expenseTotalsByCurrency[e.currency] = (expenseTotalsByCurrency[e.currency] ?? 0) + e.amount;
      }
    }

    // Use a font that supports Arabic if possible.
    final font = await PdfGoogleFonts.cairoRegular();
    final fontBold = await PdfGoogleFonts.cairoBold();
    
    const baseColor = PdfColors.blue900;
    const accentColor = PdfColors.blueGrey100;

    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return [
            // Header
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: const pw.BoxDecoration(
                color: baseColor,
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(10)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Monthly Financial Report", style: pw.TextStyle(color: PdfColors.white, fontSize: 24, fontWeight: pw.FontWeight.bold), textDirection: pw.TextDirection.rtl),
                  pw.Text(DateFormat.yMMM().format(month), style: const pw.TextStyle(color: PdfColors.white, fontSize: 18), textDirection: pw.TextDirection.rtl),
                ],
              ),
            ),
            pw.SizedBox(height: 30),

            // Summary Section
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: baseColor),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("Summary", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: baseColor), textDirection: pw.TextDirection.rtl),
                  pw.Divider(color: baseColor),
                  pw.SizedBox(height: 10),
                  if (!hasData)
                    pw.Text("No transactions recorded for this month.", textDirection: pw.TextDirection.rtl)
                  else ...[
                    // Income Section
                    if (incomeTotalsByCurrency.isNotEmpty) ...[
                      pw.Text("Income", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.green800), textDirection: pw.TextDirection.rtl),
                      ...incomeTotalsByCurrency.entries.map((e) => 
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text("Total Income (${e.key}):", style: const pw.TextStyle(fontSize: 14), textDirection: pw.TextDirection.rtl),
                            pw.Text("+${e.value.toStringAsFixed(2)} ${e.key}", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.green800), textDirection: pw.TextDirection.rtl),
                          ],
                        )
                      ),
                      pw.SizedBox(height: 10),
                    ],
                    // Expense Section
                    if (expenseTotalsByCurrency.isNotEmpty) ...[
                      pw.Text("Expenses", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.red800), textDirection: pw.TextDirection.rtl),
                      ...expenseTotalsByCurrency.entries.map((e) => 
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text("Total Expenses (${e.key}):", style: const pw.TextStyle(fontSize: 14), textDirection: pw.TextDirection.rtl),
                            pw.Text("-${e.value.toStringAsFixed(2)} ${e.key}", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.red800), textDirection: pw.TextDirection.rtl),
                          ],
                        )
                      ),
                    ],
                  ],
                ]
              )
            ),
            pw.SizedBox(height: 20),

            // Detailed Table
            if (hasData) ...[
              pw.Text("Detailed Transactions", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: baseColor), textDirection: pw.TextDirection.rtl),
              pw.SizedBox(height: 10),
              
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2), // Date
                  1: const pw.FlexColumnWidth(3), // Category
                  2: const pw.FlexColumnWidth(2), // Amount
                  3: const pw.FlexColumnWidth(1), // Curr
                  4: const pw.FlexColumnWidth(4), // Notes
                },
                children: [
                  // Header Row
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: accentColor),
                    children: ['Date', 'Category', 'Amount', 'Curr', 'Notes'].map((text) => 
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(text, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: fontBold), textDirection: pw.TextDirection.rtl)
                      )
                    ).toList(),
                  ),
                  // Data Rows
                  ...monthExpenses.map((e) => pw.TableRow(
                    decoration: pw.BoxDecoration(color: monthExpenses.indexOf(e) % 2 == 1 ? PdfColors.grey100 : PdfColors.white),
                    children: [
                      pw.Text(DateFormat('yyyy-MM-dd').format(e.date), style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
                      pw.Text(e.category, style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
                      pw.Text(e.amount.toStringAsFixed(2), style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
                      pw.Text(e.currency, style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
                      pw.Text(e.notes ?? '', style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
                    ].map((w) => pw.Padding(padding: const pw.EdgeInsets.all(8), child: w)).toList(),
                  )),
                ],
              ),
            ]
          ];
        }, 
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'report_${month.year}_${month.month}.pdf');
  }

  Future<void> exportExpensesToCSV() async {
    final expenses = ref.read(expenseListProvider);
    List<List<dynamic>> rows = [];
    rows.add(["ID", "Date", "Category", "Amount", "Currency", "Notes", "Status"]);

    for (var e in expenses) {
      rows.add([
        e.id,
        DateFormat('yyyy-MM-dd').format(e.date),
        e.category,
        e.amount,
        e.currency,
        e.notes,
        e.isPaid ? 'Paid' : 'Unpaid'
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);
    final directory = await getApplicationDocumentsDirectory();
    final path = "${directory.path}/expenses_export.csv";
    final file = File(path);
    // Add UTF-8 BOM for Excel compatibility with Arabic
    await file.writeAsString('\uFEFF$csv');
    
    // In a real app, use Share_plus or similar to share this file out
    // For now, we just save it.
    print("Exported to $path");
  }
}

final exportServiceProvider = Provider<ExportService>((ref) => ExportService(ref));
