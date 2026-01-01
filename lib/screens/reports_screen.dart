import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart' hide TextDirection;
import 'package:printing/printing.dart';
import '../providers/general_providers.dart';
import '../l10n/app_localizations.dart';
import '../providers/expense_provider.dart';
import '../services/report_service.dart';
import '../models/expense_item.dart'; // Explicit import to fix type errors
import '../services/settings_service.dart'; 

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  final _reportService = ReportService();
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(expenseListProvider);
    final currency = ref.watch(currencyProvider);
    final colorScheme = Theme.of(context).colorScheme;

    // Filter transactions
    final filtered = expenses.where((e) {
      return e.date.isAfter(_startDate.subtract(const Duration(days: 1))) && 
             e.date.isBefore(_endDate.add(const Duration(days: 1)));
    }).toList();

    final income = filtered.where((e) => e.type == 'income').fold(0.0, (sum, e) => sum + e.amount);
    final expense = filtered.where((e) => e.type == 'expense').fold(0.0, (sum, e) => sum + e.amount);
    final net = income - expense;

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: CustomScrollView(
          slivers: [
            SliverAppBar.medium(
              title: Text(AppLocalizations.of(context)?.translate('reports_title') ?? 'Reports'),
              expandedHeight: 120,
              floating: true,
              pinned: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.picture_as_pdf),
                  onPressed: filtered.isEmpty ? null : () => _printPdf(filtered, income, expense, net, currency),
                ),
              ],
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Date Range Selector
                    Card(
                      elevation: 0,
                      color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: colorScheme.outlineVariant)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildDateButton(AppLocalizations.of(context)?.translate('from_date') ?? 'From', _startDate, (date) => setState(() => _startDate = date)),
                            ),
                            Container(width: 1, height: 40, color: colorScheme.outlineVariant, margin: const EdgeInsets.symmetric(horizontal: 16)),
                            Expanded(
                              child: _buildDateButton(AppLocalizations.of(context)?.translate('to_date') ?? 'To', _endDate, (date) => setState(() => _endDate = date)),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Summary Cards
                    Row(
                      children: [
                        Expanded(child: _buildStatCard(AppLocalizations.of(context)?.translate('income') ?? 'Income', income, Colors.green, currency)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildStatCard(AppLocalizations.of(context)?.translate('expense') ?? 'Expenses', expense, Colors.red, currency)),
                      ],
                    ).animate().fadeIn().slideY(begin: 0.1),
                    const SizedBox(height: 12),
                    _buildStatCard(AppLocalizations.of(context)?.translate('net_savings') ?? 'Net Savings', net, net >= 0 ? Colors.blue : Colors.orange, currency, isWide: true)
                        .animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

                    const SizedBox(height: 32),
                    
                    // Analysis Charts
                    if (filtered.isNotEmpty) ...[
                      Text(AppLocalizations.of(context)?.translate('expense_breakdown') ?? 'Expense Breakdown', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      SizedBox(height: 250, child: _buildCategoryPieChart(filtered, colorScheme)),
                      const SizedBox(height: 32),

                      Text(AppLocalizations.of(context)?.translate('financial_overview') ?? 'Financial Overview', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      SizedBox(height: 250, child: _buildOverviewBarChart(income, expense, net, colorScheme)),
                      const SizedBox(height: 32),
                    ],

                    // Generate Button
                    if (_isGenerating)
                      const Center(child: CircularProgressIndicator())
                    else
                      FilledButton.icon(
                        onPressed: filtered.isEmpty ? null : () => _printPdf(filtered, income, expense, net, currency),
                        icon: const Icon(Icons.print),
                        label: Text(AppLocalizations.of(context)?.translate('export_pdf') ?? 'Export PDF'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ).animate().scale(),
                    
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 32),
                        child: Center(child: Text(AppLocalizations.of(context)?.translate('no_data') ?? 'No Data')),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateButton(String label, DateTime date, Function(DateTime) onChanged) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (picked != null) onChanged(picked);
      },
      borderRadius: BorderRadius.circular(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.outline)),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16),
              const SizedBox(width: 8),
              Text(
                DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(date),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, double value, Color color, String currency, {bool isWide = false}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            '${value.toStringAsFixed(0)} $currency',
            style: TextStyle(
              fontSize: isWide ? 32 : 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _printPdf(List filteredExpenses, double income, double expense, double net, String currency) async {
    setState(() => _isGenerating = true);
    
    try {
      // 1. Get Base Expenses (already filtered by date)
      final List<ExpenseItem> baseTransactions = filteredExpenses.cast<ExpenseItem>().toList();

      // 2. Fetch other modules
      final freelanceProjects = ref.read(freelanceListProvider);
      final savingsEntries = ref.read(savingsListProvider);
      final debtItems = ref.read(debtListProvider);

      // 3. Convert to ExpenseItem
      final List<ExpenseItem> extraTransactions = [];

      // Freelance -> Income
      for (var p in freelanceProjects) {
        // Adv Payment
        if (p.advancePayment > 0) {
          extraTransactions.add(ExpenseItem(
            id: 'freelance_adv_${p.id}',
            amount: p.advancePayment,
            date: p.startDate,
            category: 'Freelance',
            type: 'income',
            currency: 'EGP', 
            notes: '${p.projectName} (Advance) - Client: ${p.clientName}', 
            isPaid: true,
          ));
        }
        // Final Payment (if paid)
        if (p.paymentStatus == 'Paid in Full' || p.paymentStatus == 'Completed') { 
           final remaining = p.agreedAmount - p.advancePayment;
           if (remaining > 0) {
             extraTransactions.add(ExpenseItem(
              id: 'freelance_final_${p.id}',
              amount: remaining,
              date: p.deliveryDate, 
              category: 'Freelance',
              type: 'income',
              currency: 'EGP',
              notes: '${p.projectName} (Final) - Client: ${p.clientName}',
              isPaid: true,
            ));
           }
        }
      }

      // Savings -> Expense (Transfer)
      for (var s in savingsEntries) {
        extraTransactions.add(ExpenseItem(
          id: 'savings_${s.id}',
          amount: s.amount,
          date: s.date,
          category: 'Savings',
          type: 'expense', 
          currency: 'EGP',
          notes: '${s.goal} (${s.type})',
          isPaid: true,
        ));
      }

      // Debts -> Expense (Repayment)
      for (var d in debtItems) {
        if (d.amountPaid > 0) {
           // Skipping as decided
        }
      }

      // 4. Combine and Filter Extra Transactions by Date
      final combined = [...baseTransactions];
      for (var t in extraTransactions) {
        if (t.date.isAfter(_startDate.subtract(const Duration(days: 1))) && 
            t.date.isBefore(_endDate.add(const Duration(days: 1)))) {
          combined.add(t);
        }
      }
      
      // Sort combined
      combined.sort((a, b) => b.date.compareTo(a.date));

      final pdfBytes = await _reportService.generateReport(
        combined,
        _startDate,
        _endDate,
        AppLocalizations.of(context),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: 'Financial_Report_${DateFormat('yyyyMMdd').format(DateTime.now())}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Widget _buildCategoryPieChart(List<ExpenseItem> filtered, ColorScheme colorScheme) {
    final expenses = filtered.where((e) => e.type == 'expense').toList();
    if (expenses.isEmpty) return Center(child: Text(AppLocalizations.of(context)?.translate('no_expense_data') ?? 'No expense data'));

    final Map<String, double> categoryTotals = {};
    for (var e in expenses) {
      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
    }

    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final sortedEntries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value)); // Sort descending

    // Limit to top 5 categories + Others for clarity
    final topEntries = sortedEntries.take(5).toList();
    if (sortedEntries.length > 5) {
      final otherTotal = sortedEntries.skip(5).fold(0.0, (sum, e) => sum + e.value);
      topEntries.add(MapEntry('Others', otherTotal));
    }

    final List<Color> palette = [
      colorScheme.primary,
      colorScheme.secondary,
      colorScheme.tertiary,
      colorScheme.error,
      Colors.indigo,
      Colors.teal,
    ];

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: topEntries.asMap().entries.map((entry) {
                final idx = entry.key;
                final cat = entry.value;
                final percent = (cat.value / total) * 100;
                final color = palette[idx % palette.length];
                return PieChartSectionData(
                  color: color,
                  value: cat.value,
                  title: '${percent.toStringAsFixed(0)}%',
                  radius: 50,
                  titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: topEntries.asMap().entries.map((entry) {
              final idx = entry.key;
              final cat = entry.value;
              final color = palette[idx % palette.length];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(cat.key, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewBarChart(double income, double expense, double net, ColorScheme colorScheme) {
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;
    final double maxY = [income, expense, net].reduce((a, b) => a > b ? a : b) * 1.2;

    // In LTR: Income(0), Expense(1), Net(2)
    // In RTL: Income(2), Expense(1), Net(0) -> Visual: Net, Expense, Income (Left to Right)
    // Actually, RTL Users expect Start (Right) to be Income. 
    // FL_Chart is LTR always (0 is Left).
    // So for "Income on Right", Income should have higher X value? 
    // No, charts usually flow Time/Categories LTR. But for Side-by-Side comparison context:
    // LTR: Income | Expense | Net
    // RTL: Income | Expense | Net (Reading from Right)
    // So Income should be at visual Right (X=2), Net at visual Left (X=0).
    // Yes.
    
    final incomeX = isRtl ? 2 : 0;
    const expenseX = 1;
    final netX = isRtl ? 0 : 2;

    return AspectRatio(
      aspectRatio: 1.5,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
               getTooltipColor: (_) => colorScheme.surfaceContainerHighest,
               getTooltipItem: (group, groupIndex, rod, rodIndex) {
                 String label;
                 if (group.x == incomeX) {
                   label = AppLocalizations.of(context)?.translate('income') ?? 'Income';
                 } else if (group.x == expenseX) label = AppLocalizations.of(context)?.translate('expense') ?? 'Expense';
                 else label = AppLocalizations.of(context)?.translate('net_savings') ?? 'Net';
                 return BarTooltipItem(
                   '$label\n',
                   TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.bold),
                   children: [
                     TextSpan(
                       text: rod.toY.toStringAsFixed(0),
                       style: TextStyle(color: rod.color, fontWeight: FontWeight.w500),
                     ),
                   ],
                 );
               }
            )
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const style = TextStyle(fontWeight: FontWeight.bold, fontSize: 12);
                  String text = '';
                  if (value.toInt() == incomeX) {
                    text = AppLocalizations.of(context)?.translate('income') ?? 'Income';
                  } else if (value.toInt() == expenseX) text = AppLocalizations.of(context)?.translate('expense') ?? 'Expense';
                  else if (value.toInt() == netX) text = AppLocalizations.of(context)?.translate('net_savings') ?? 'Net';
                  
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(text, style: style),
                  );
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 5,
            getDrawingHorizontalLine: (value) => FlLine(color: colorScheme.outlineVariant.withOpacity(0.5), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(
              x: incomeX,
              barRods: [
                BarChartRodData(
                  toY: income,
                  gradient: LinearGradient(
                    colors: [colorScheme.tertiary.withOpacity(0.6), colorScheme.tertiary],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                  width: 30,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  backDrawRodData: BackgroundBarChartRodData(show: true, toY: maxY, color: colorScheme.surfaceContainerHighest.withOpacity(0.3)),
                )
              ]
            ),
            BarChartGroupData(
              x: expenseX,
              barRods: [
                BarChartRodData(
                  toY: expense,
                  gradient: LinearGradient(
                    colors: [colorScheme.error.withOpacity(0.6), colorScheme.error],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                  width: 30,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  backDrawRodData: BackgroundBarChartRodData(show: true, toY: maxY, color: colorScheme.surfaceContainerHighest.withOpacity(0.3)),
                )
              ]
            ),
            BarChartGroupData(
              x: netX,
              barRods: [
                BarChartRodData(
                  toY: net,
                  gradient: LinearGradient(
                    colors: net >= 0 
                      ? [colorScheme.primary.withOpacity(0.6), colorScheme.primary] 
                      : [Colors.orange.shade400, Colors.orange.shade700],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                  width: 30,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  backDrawRodData: BackgroundBarChartRodData(show: true, toY: maxY, color: colorScheme.surfaceContainerHighest.withOpacity(0.3)),
                )
              ]
            ),
          ],
        ),
      ),
    );
  }
}
