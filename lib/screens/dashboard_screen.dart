import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'calendar_screen.dart';
import 'reports_screen.dart';
import 'ai_advisor_screen.dart'; // import
import 'financial_health_screen.dart';
import 'savings_screen.dart';
import 'debts_screen.dart';
import 'goals_screen.dart';
import '../models/expense_item.dart';
import '../providers/dashboard_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/general_providers.dart';
import '../services/insights_service.dart';
import '../services/settings_service.dart';
import '../services/financial_health_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/mini_charts.dart';

import '../l10n/app_localizations.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(dashboardMetricsProvider);
    final smartInsights = ref.read(insightsServiceProvider).getSmartInsights(context);
    final healthService = ref.watch(financialHealthServiceProvider);
    final healthScore = healthService.calculateOverallScore();
    final healthGrade = healthService.getGrade(healthScore);
    final expenses = ref.watch(expenseListProvider);
    final currency = ref.watch(currencyProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 1. Collapsing App Bar
          SliverAppBar.medium(
            title: Text(AppLocalizations.of(context)?.translate('nav_home') ?? 'Dashboard'), 
            actions: [
              IconButton(
                icon: const Icon(Icons.psychology, color: Colors.purpleAccent),
                tooltip: 'Ask AI Advisor',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiAdvisorScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.bar_chart),
                tooltip: AppLocalizations.of(context)?.translate('reports_title') ?? 'Reports',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.calendar_month), 
                tooltip: AppLocalizations.of(context)?.translate('select_date') ?? 'Calendar',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalendarScreen()))
              ),
              IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
            ],
            expandedHeight: 120, // Customize height if needed
            floating: true,
            pinned: true,
          ),

          // 2. Main Content
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Financial Health Score Card
                _buildHealthScoreCard(context, healthScore, healthGrade).animate().fadeIn().slideY(begin: -0.1),
                
                const SizedBox(height: 16),
                
                // Smart Insights Section
                if (smartInsights.isNotEmpty)
                  ...smartInsights.take(3).map((insight) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: insight.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: insight.color.withOpacity(0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(insight.icon, color: insight.color),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                insight.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: insight.color,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(insight.message, style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                        if (insight.actionLabel != null)
                          TextButton(
                            onPressed: () => _handleInsightAction(context, ref, insight.actionLabel!),
                            style: TextButton.styleFrom(
                              foregroundColor: insight.color,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: Text(insight.actionLabel!, style: const TextStyle(fontSize: 12)),
                          ),
                      ],
                    ),
                  )).toList().animate(interval: 100.ms).fadeIn().slideX(),
                
                const SizedBox(height: 10),

                // KPIs (Horizontal Scroll)
                SizedBox(
                  height: 200, // Increased to prevent overflow
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                       _buildMetricCard(context, AppLocalizations.of(context)?.translate('net_savings') ?? 'Net Savings', metrics['netSavings'] ?? 0.0, currency, const Color(0xFF7C3AED), Icons.savings).animate().slideX(duration: 400.ms),
                       _buildMetricCard(context, AppLocalizations.of(context)?.translate('annual_income') ?? 'Total Income', metrics['totalIncome'] ?? 0.0, currency, const Color(0xFF10B981), Icons.attach_money).animate(delay: 100.ms).slideX(),
                       _buildMetricCard(context, AppLocalizations.of(context)?.translate('total_expenses') ?? 'Total Expenses', metrics['totalExpenses'] ?? 0.0, currency, const Color(0xFFF43F5E), Icons.money_off).animate(delay: 200.ms).slideX(),
                       _buildMetricCard(context, AppLocalizations.of(context)?.translate('investments') ?? 'Investments', metrics['totalInvestments'] ?? 0.0, 'USD', const Color(0xFF06B6D4), Icons.trending_up).animate(delay: 300.ms).slideX(), 
                       _buildMetricCard(context, AppLocalizations.of(context)?.translate('remaining_debt') ?? 'Remaining Debt', metrics['totalDebts'] ?? 0.0, currency, const Color(0xFFF472B6), Icons.credit_card).animate(delay: 400.ms).slideX(),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Upcoming Bills Section
                _buildUpcomingBills(context, expenses),

                const SizedBox(height: 24),
                
                // Expense Analysis Section Header
                _buildSectionHeader(
                  context, 
                  AppLocalizations.of(context)?.translate('expense_analysis') ?? 'Expense Analysis',
                  Icons.pie_chart_outline,
                  const Color(0xFF7C3AED),
                ),
                const SizedBox(height: 16),
                
                // Pie Chart with Premium Container
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF7C3AED).withOpacity(0.08),
                        const Color(0xFF06B6D4).withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF7C3AED).withOpacity(0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF7C3AED).withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    height: 260,
                    child: expenses.isEmpty 
                        ? Center(child: Text(AppLocalizations.of(context)?.translate('no_data') ?? 'No Data')) 
                        : _buildExpensePieChart(context, expenses),
                  ),
                ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),

                 const SizedBox(height: 24),
                 
                 // Cash Flow Section Header
                 _buildSectionHeader(
                   context,
                   AppLocalizations.of(context)?.translate('cash_flow') ?? 'Cash Flow',
                   Icons.show_chart,
                   const Color(0xFF06B6D4),
                 ),
                 const SizedBox(height: 16),
                 
                 // Line Chart with Enhanced Container
                 Container(
                   height: 240,
                   padding: const EdgeInsets.all(20),
                   decoration: BoxDecoration(
                     gradient: LinearGradient(
                       begin: Alignment.topLeft,
                       end: Alignment.bottomRight,
                       colors: [
                         const Color(0xFF06B6D4).withOpacity(0.08),
                         const Color(0xFF7C3AED).withOpacity(0.05),
                       ],
                     ),
                     borderRadius: BorderRadius.circular(24),
                     border: Border.all(
                       color: const Color(0xFF06B6D4).withOpacity(0.2),
                     ),
                     boxShadow: [
                       BoxShadow(
                         color: const Color(0xFF06B6D4).withOpacity(0.1),
                         blurRadius: 20,
                         offset: const Offset(0, 8),
                       ),
                     ],
                   ),
                   child: _buildExpenseLineChart(context, expenses),
                 ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.95, 0.95)),
                 
                 const SizedBox(height: 120), // Bottom padding for FAB and NavigationBar
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // --- Action Handler ---
  void _handleInsightAction(BuildContext context, WidgetRef ref, String action) {
    // Handle all insight action types
    if (action.contains('Budget') || action.contains('Review Budget')) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalsScreen()));
    } else if (action.contains('Invest')) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const SavingsScreen())); 
    } else if (action.contains('Debt') || action.contains('Pay Now') || action.contains('Pay')) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const DebtsScreen()));
    } else if (action.contains('Saving') || action.contains('Start Saving') || action.contains('Savings Plan')) {
      // Navigate to Savings screen for saving-related actions
      Navigator.push(context, MaterialPageRoute(builder: (_) => const SavingsScreen()));
    } else if (action.contains('Review Expenses') || action.contains('Expense')) {
      // Navigate back to expenses tab (index 2 in main screen)
      // For now, just show a message since we're already on dashboard
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tap the Expenses tab to review your spending')),
      );
    } else if (action.contains('Deposit') || action.contains('Goal')) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalsScreen()));
    }
  }

  // --- Widgets ---

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withOpacity(0.7)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ).animate().fadeIn().slideX(begin: -0.05);
  }

  Widget _buildHealthScoreCard(BuildContext context, double score, String grade) {
    Color gradeColor;
    if (grade == 'A' || grade == 'B') {
      gradeColor = const Color(0xFF10B981); // Mint Green (Success)
    } else if (grade == 'C') {
      gradeColor = const Color(0xFFF59E0B); // Amber Warning
    } else {
      gradeColor = const Color(0xFFF43F5E); // Rose Red
    }

    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(24),
      gradientColors: [
        gradeColor.withOpacity(0.15),
        gradeColor.withOpacity(0.05),
      ],
      borderColor: gradeColor.withOpacity(0.3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.health_and_safety, color: gradeColor),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context)?.translate('financial_health') ?? 'Financial Health',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)?.translate('health_score_msg') ?? 'Your financial health is looking good!',
                  style: TextStyle(color: Colors.grey[700], fontSize: 13),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: gradeColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${AppLocalizations.of(context)?.translate('grade') ?? 'Grade'}: $grade',
                    style: TextStyle(fontWeight: FontWeight.bold, color: gradeColor),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 80,
            width: 80,
            child: GradientCircularProgress(
              progress: score / 100,
              size: 80,
              strokeWidth: 8, // Thicker
              colors: [gradeColor, gradeColor], // Solid color to prevent artifacts
              center: Text(
                '${score.toInt()}',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: gradeColor),
              ),
              backgroundColor: gradeColor.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, double value, String currency, Color color, IconData icon) {
    // Generate sample trend data for sparkline with more variance for visual appeal
    final trendData = List.generate(10, (i) => value * (0.8 + (i / 20) + (i % 4) * 0.1));
    
    return Container(
      width: 170, // Slightly wider
      margin: const EdgeInsets.only(left: 8, right: 8, bottom: 8), 
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(20),
        gradientColors: [
          color.withOpacity(0.2), // Richer background
          color.withOpacity(0.05),
        ],
        borderColor: color.withOpacity(0.4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                Icon(Icons.more_horiz, color: color.withOpacity(0.5), size: 16),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title, 
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant, 
                fontSize: 12, 
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            AnimatedCounter(
              value: value,
              style: TextStyle(
                fontSize: 22, 
                fontWeight: FontWeight.w800, 
                color: color, // Use the metric color for the text too
                height: 1.1,
              ),
            ),
            Text(currency, style: TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500)),
            const Spacer(),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SparklineChart(
                data: trendData,
                color: color,
                height: 35,
                width: double.infinity,
                strokeWidth: 2,
                fillGradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [color.withOpacity(0.3), color.withOpacity(0.0)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ... (Keep handleInsightAction)

  Widget _buildExpensePieChart(BuildContext context, List<ExpenseItem> expenses) {
    final Map<String, double> data = {};
    for (var e in expenses) {
      data[e.category] = (data[e.category] ?? 0) + e.amount;
    }
    
    // Curated Palette for Pie Chart - Royal Purple Theme
    final palette = [
      const Color(0xFF7C3AED), // Electric Violet (Primary)
      const Color(0xFF06B6D4), // Cyan Teal (Secondary)
      const Color(0xFF10B981), // Mint Green (Success)
      const Color(0xFFF472B6), // Neon Pink (Accent)
      const Color(0xFFF43F5E), // Rose Red
      const Color(0xFF8B5CF6), // Light Violet
      const Color(0xFF22D3EE), // Electric Cyan
      const Color(0xFF5B21B6), // Deep Purple
    ];

    final total = data.values.fold(0.0, (sum, v) => sum + v);
    
    final List<PieChartSectionData> sections = data.entries.toList().asMap().entries.map((entry) {
      final idx = entry.key;
      final e = entry.value;
      final percentage = total > 0 ? (e.value / total * 100) : 0;
      final isLarge = percentage > 15;
      
      return PieChartSectionData(
        color: palette[idx % palette.length],
        value: e.value,
        title: '${percentage.toStringAsFixed(0)}%',
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
        radius: isLarge ? 80 : 70,
        titlePositionPercentageOffset: 0.6,
        badgeWidget: _buildPieBadge(e.key, palette[idx % palette.length]),
        badgePositionPercentageOffset: 1.1,
      );
    }).toList();

    return PieChart(
      PieChartData(
        sections: sections,
        centerSpaceRadius: 40,
        sectionsSpace: 4,
        startDegreeOffset: -90,
      ),
    );
  }

  Widget _buildPieBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Text(
        label, 
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold),
      ),
    ).animate().scale();
  }

  Widget _buildExpenseLineChart(BuildContext context, List<ExpenseItem> expenses) {
    if (expenses.isEmpty) return Center(child: Text(AppLocalizations.of(context)?.translate('no_data') ?? 'No Data'));

    // ... (Grouping logic same as before) ...
    final now = DateTime.now();
    final Map<int, double> dailyTotals = {};
    for (var e in expenses) {
      if (e.date.year == now.year && e.date.month == now.month) {
        final day = e.date.day;
        dailyTotals[day] = (dailyTotals[day] ?? 0) + e.amount;
      }
    }

    final List<FlSpot> spots = [];
    // Ensure smooth line by filling gaps with 0 or previous value? 
    // For cash flow, gaps usually mean 0 expense.
    for (int i = 1; i <= now.day; i++) {
      spots.add(FlSpot(i.toDouble(), dailyTotals[i] ?? 0));
    }

    final gradientColors = [
      const Color(0xFF7C3AED), // Electric Violet
      const Color(0xFFA78BFA), // Light Violet
    ];

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1000, // Dynamic?
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.withOpacity(0.1),
            strokeWidth: 1,
            dashArray: [5, 5],
          ),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 5,
              getTitlesWidget: (value, meta) {
                if (value.toInt() % 5 == 1 || value.toInt() == now.day) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(value.toInt().toString(), style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF7C3AED), // Electric Violet
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: Colors.white,
                  strokeWidth: 2,
                  strokeColor: const Color(0xFF7C3AED), // Electric Violet
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradientColors.map((color) => color.withOpacity(0.3)).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ... (Keep existing methods: _buildHealthScoreCard, _buildUpcomingBills)


  Widget _buildUpcomingBills(BuildContext context, List<ExpenseItem> expenses) {
    // Filter logic: unpaid expenses + future date OR unpaid recurring
    final upcoming = expenses.where((e) {
      if (e.isPaid) return false;
      if (e.type != 'expense') return false;
      // It's a bill if it's unpaid. 
      return true;
    }).toList();
    
    // Sort by date soonest first
    upcoming.sort((a, b) => a.date.compareTo(b.date));

    // Take top 3
    final topBills = upcoming.take(3).toList();

    if (topBills.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header with Icon
        _buildSectionHeader(
          context,
          AppLocalizations.of(context)?.translate('upcoming_bills') ?? 'Upcoming Bills',
          Icons.notifications_active,
          const Color(0xFFF59E0B), // Amber
        ),
        const SizedBox(height: 16),
        ...topBills.map((e) {
          final daysLeft = e.date.difference(DateTime.now()).inDays;
          
          String dueText;
          if (daysLeft < 0) {
            dueText = (AppLocalizations.of(context)?.translate('due_late') ?? 'Overdue {days} days')
                .replaceAll('{days}', daysLeft.abs().toString());
          } else if (daysLeft == 0) {
            dueText = AppLocalizations.of(context)?.translate('due_today') ?? 'Due Today';
          } else {
            dueText = (AppLocalizations.of(context)?.translate('due_future') ?? 'Due in {days} days')
                .replaceAll('{days}', daysLeft.toString());
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.orange.withOpacity(0.2),
                  child: const Icon(Icons.receipt, color: Colors.orange, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.category, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        '${e.amount} ${e.currency} • $dueText', 
                        style: TextStyle(fontSize: 12, color: Colors.grey[700])
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().slideX();
        }),
      ],
    );
  }
}
