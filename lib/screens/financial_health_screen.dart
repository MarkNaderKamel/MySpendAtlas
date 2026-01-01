import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../l10n/app_localizations.dart';
import '../services/financial_health_service.dart';
import 'ai_advisor_screen.dart';

class FinancialHealthScreen extends ConsumerWidget {
  const FinancialHealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthService = ref.watch(financialHealthServiceProvider);
    final l10n = AppLocalizations.of(context);
    
    // Calculate metrics
    final overallScore = healthService.calculateOverallScore();
    final grade = healthService.getGrade(overallScore);
    final message = healthService.getMotivationalMessage(grade, l10n);
    final breakdown = healthService.getScoreBreakdown();
    final rawMetrics = healthService.getRawMetrics();
    final recommendations = healthService.getRecommendations(l10n);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar.medium(
              title: Text(l10n?.translate('financial_health') ?? 'Financial Health'),
              actions: [
                 IconButton(
                  icon: const Icon(Icons.psychology, color: Colors.purpleAccent),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => const AiAdvisorScreen(
                      initialQuery: 'How can I improve my financial health score?',
                    ),
                  )),
                ),
              ],
              expandedHeight: 120,
              floating: true,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _getScoreColor(overallScore).withOpacity(0.2),
                        colorScheme.surface,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Main Content
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Score Circle
                  Center(
                    child: _buildScoreCircle(context, overallScore, grade),
                  ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

                  const SizedBox(height: 16),

                  // Motivational Message
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: _getScoreColor(overallScore).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: _getScoreColor(overallScore).withOpacity(0.3)),
                      ),
                      child: Text(
                        message,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _getScoreColor(overallScore),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: 32),

                  // Metrics Breakdown
                  Text(
                    l10n?.translate('health_score') ?? 'Score Breakdown',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 16),

                  _buildMetricCard(
                    context,
                    l10n?.translate('savings_log') ?? 'Savings Rate',
                    '${(rawMetrics['savingsRate'] as double).toStringAsFixed(1)}%',
                    'Goal: 20%+',
                    _getStatusFromScore(breakdown['savingsRate']!),
                    Icons.savings,
                    Colors.green,
                  ).animate().slideX(delay: 500.ms),

                  _buildMetricCard(
                    context,
                    l10n?.translate('debts') ?? 'Debt-to-Income',
                    '${(rawMetrics['debtToIncomeRatio'] as double).toStringAsFixed(1)}%',
                    'Goal: < 36%',
                    _getStatusFromScore(breakdown['debtToIncome']!),
                    Icons.money_off,
                    Colors.orange,
                  ).animate().slideX(delay: 600.ms),

                  _buildMetricCard(
                    context,
                    l10n?.translate('rec_emergency_fund') ?? 'Emergency Fund',
                    '${rawMetrics['emergencyFundMonths']}',
                    'Goal: 3-6 Mo',
                    _getStatusFromScore(breakdown['emergencyFund']!),
                    Icons.shield,
                    Colors.blue,
                  ).animate().slideX(delay: 700.ms),

                  _buildMetricCard(
                    context,
                    l10n?.translate('rec_diversify_invest') ?? 'Investment Diversity',
                    '${rawMetrics['investmentDiversity']}',
                    'Goal: High',
                    _getStatusFromScore(breakdown['investmentDiversity']!),
                    Icons.pie_chart,
                    Colors.purple,
                  ).animate().slideX(delay: 800.ms),

                  _buildMetricCard(
                    context,
                    l10n?.translate('rec_budget_adherence') ?? 'Budget Adherence',
                    '${(rawMetrics['budgetAdherence'] as double).toStringAsFixed(0)}%',
                    'Goal: 100%',
                    _getStatusFromScore(breakdown['budgetAdherence']!),
                    Icons.check_circle,
                    Colors.teal,
                  ).animate().slideX(delay: 900.ms),

                  const SizedBox(height: 32),

                  // Recommendations
                  Text(
                    l10n?.translate('ai_advisor') ?? 'Recommendations',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ).animate().fadeIn(delay: 1000.ms),

                  const SizedBox(height: 16),

                  ...recommendations.asMap().entries.map((entry) {
                    final index = entry.key;
                    final rec = entry.value;
                    return _buildRecommendationCard(context, rec)
                        .animate()
                        .fadeIn(delay: (1100 + index * 100).ms)
                        .slideY(begin: 0.1);
                  }),
                  
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusFromScore(double score) {
    if (score >= 80) return 'Excellent';
    if (score >= 60) return 'Good';
    if (score >= 40) return 'Fair';
    return 'Poor';
  }

  Widget _buildScoreCircle(BuildContext context, double score, String grade) {
    // 0-100 score
    return CircularPercentIndicator(
      radius: 80.0,
      lineWidth: 13.0,
      animation: true,
      percent: score / 100,
      center: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            score.toStringAsFixed(0),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 40.0,
            ),
          ),
          Text(
            grade,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24.0,
              color: _getScoreColor(score),
            ),
          ),
        ],
      ),
      circularStrokeCap: CircularStrokeCap.round,
      progressColor: _getScoreColor(score),
      backgroundColor: Colors.grey.shade200,
    );
  }

  Widget _buildMetricCard(
    BuildContext context,
    String title,
    String value,
    String goal,
    String status, // 'Good', 'Warning', 'Danger'
    IconData icon,
    Color color,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    
    // Status color
    Color statusColor;
    if (status == 'Good' || status == 'Excellent') {
      statusColor = Colors.green;
    } else if (status == 'Warning' || status == 'Fair') statusColor = Colors.orange;
    else statusColor = Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  goal,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(status, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(BuildContext context, HealthRecommendation rec) {
    final colorScheme = Theme.of(context).colorScheme;
    
    Color cardColor;
    Color borderColor;

    switch (rec.type) {
      case RecommendationType.warning:
        cardColor = Colors.orange.withOpacity(0.1);
        borderColor = Colors.orange.withOpacity(0.3);
        break;
      case RecommendationType.success:
        cardColor = Colors.green.withOpacity(0.1);
        borderColor = Colors.green.withOpacity(0.3);
        break;
      case RecommendationType.action:
        cardColor = Colors.blue.withOpacity(0.1);
        borderColor = Colors.blue.withOpacity(0.3);
        break;
      default:
        cardColor = colorScheme.surfaceContainerHighest.withOpacity(0.3);
        borderColor = colorScheme.outlineVariant;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rec.icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rec.title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  rec.message,
                  style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.blue;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }
}
