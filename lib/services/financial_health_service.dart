import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/expense_provider.dart';
import '../providers/general_providers.dart';
import '../providers/budget_provider.dart';
import '../l10n/app_localizations.dart'; // import

/// Represents a financial health recommendation
class HealthRecommendation {
  final String title;
  final String message;
  final String icon;
  final RecommendationType type;
  final double priority;

  HealthRecommendation({
    required this.title,
    required this.message,
    required this.icon,
    required this.type,
    required this.priority,
  });
}

enum RecommendationType { warning, success, info, action }

/// Service to calculate comprehensive financial health metrics
class FinancialHealthService {
  final Ref ref;

  FinancialHealthService(this.ref);

  /// Calculate the overall financial health score (0-100)
  double calculateOverallScore() {
    final savingsScore = _getSavingsRateScore();
    final debtScore = _getDebtToIncomeScore();
    final emergencyScore = _getEmergencyFundScore();
    final investmentScore = _getInvestmentDiversityScore();
    final budgetScore = _getBudgetAdherenceScore();

    // Weighted average
    return (savingsScore * 0.25) +
           (debtScore * 0.25) +
           (emergencyScore * 0.20) +
           (investmentScore * 0.15) +
           (budgetScore * 0.15);
  }

  /// Get letter grade based on score
  String getGrade(double score) {
    if (score >= 90) return 'A+';
    if (score >= 80) return 'A';
    if (score >= 70) return 'B';
    if (score >= 60) return 'C';
    if (score >= 50) return 'D';
    return 'F';
  }

  /// Get motivational message based on grade
  String getMotivationalMessage(String grade, AppLocalizations? l10n) {
    if (l10n == null) return '';
    switch (grade) {
      case 'A+': return l10n.translate('health_grade_A_plus');
      case 'A': return l10n.translate('health_grade_A');
      case 'B': return l10n.translate('health_grade_B');
      case 'C': return l10n.translate('health_grade_C');
      case 'D': return l10n.translate('health_grade_D');
      default: return l10n.translate('health_grade_F');
    }
  }

  /// Calculate savings rate (monthly savings / monthly income)
  double getSavingsRate() {
    final expenses = ref.read(expenseListProvider);
    final now = DateTime.now();
    
    double monthlyIncome = 0;
    double monthlyExpenses = 0;
    
    for (var e in expenses) {
      if (e.date.month == now.month && e.date.year == now.year) {
        if (e.type == 'income') {
          monthlyIncome += e.amount;
        } else {
          monthlyExpenses += e.amount;
        }
      }
    }
    
    if (monthlyIncome == 0) return 0;
    return ((monthlyIncome - monthlyExpenses) / monthlyIncome) * 100;
  }

  double _getSavingsRateScore() {
    final rate = getSavingsRate();
    // Target: 20% savings rate = 100 score
    // 0% = 0, 20%+ = 100
    return (rate / 20 * 100).clamp(0, 100);
  }

  /// Calculate debt-to-income ratio
  double getDebtToIncomeRatio() {
    final debts = ref.read(debtListProvider);
    final expenses = ref.read(expenseListProvider);
    final now = DateTime.now();
    
    // Calculate monthly debt payments (simplified: remaining / 12)
    double monthlyDebtPayments = 0;
    for (var d in debts) {
      if (d.remainingAmount > 0) {
        monthlyDebtPayments += d.remainingAmount / 12;
      }
    }
    
    // Calculate monthly income
    double monthlyIncome = 0;
    for (var e in expenses) {
      if (e.date.month == now.month && e.date.year == now.year && e.type == 'income') {
        monthlyIncome += e.amount;
      }
    }
    
    // Use annual income / 12 if no income this month
    if (monthlyIncome == 0) {
      monthlyIncome = ref.read(totalAnnualIncomeProvider) / 12;
    }
    
    if (monthlyIncome == 0) return 0;
    return (monthlyDebtPayments / monthlyIncome) * 100;
  }

  double _getDebtToIncomeScore() {
    final ratio = getDebtToIncomeRatio();
    // Target: 0% = 100, 36%+ = 0 (36% is the max recommended DTI)
    if (ratio >= 36) return 0;
    return ((36 - ratio) / 36 * 100).clamp(0, 100);
  }

  /// Calculate how many months of expenses are covered by savings
  int getEmergencyFundMonths() {
    final savings = ref.read(savingsListProvider);
    final expenses = ref.read(expenseListProvider);
    final now = DateTime.now();
    
    // Total savings
    double totalSavings = savings.fold(0.0, (sum, s) => sum + s.amount);
    
    // Average monthly expenses (last 3 months)
    double totalExpenses = 0;
    int monthsCounted = 0;
    
    for (int i = 0; i < 3; i++) {
      final month = DateTime(now.year, now.month - i, 1);
      final monthExpenses = expenses.where((e) => 
        e.type == 'expense' && 
        e.date.month == month.month && 
        e.date.year == month.year
      ).fold(0.0, (sum, e) => sum + e.amount);
      
      if (monthExpenses > 0) {
        totalExpenses += monthExpenses;
        monthsCounted++;
      }
    }
    
    final avgMonthlyExpenses = monthsCounted > 0 ? totalExpenses / monthsCounted : 1;
    
    return (totalSavings / avgMonthlyExpenses).floor();
  }

  double _getEmergencyFundScore() {
    final months = getEmergencyFundMonths();
    // Target: 6 months = 100
    return (months / 6 * 100).clamp(0, 100);
  }

  /// Calculate investment diversity (number of different asset types)
  int getInvestmentDiversity() {
    final investments = ref.read(investmentListProvider);
    final types = investments.map((i) => i.type).toSet();
    return types.length;
  }

  double _getInvestmentDiversityScore() {
    final diversity = getInvestmentDiversity();
    // Target: 5 different types = 100
    return (diversity / 5 * 100).clamp(0, 100);
  }

  /// Calculate how well user sticks to budget
  double getBudgetAdherence() {
    final budgetList = ref.read(budgetListProvider);
    final expenses = ref.read(expenseListProvider);
    final now = DateTime.now();
    
    // Get planned expenses for current month
    double plannedExpenses = 0;
    for (var b in budgetList) {
      if (b.type != 'Income') {
        plannedExpenses += b.monthlyAmounts[now.month] ?? 0;
      }
    }
    
    // Get actual expenses for current month
    double actualExpenses = expenses
        .where((e) => e.type == 'expense' && e.date.month == now.month && e.date.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);
    
    if (plannedExpenses == 0) return 100; // No budget set, assume good
    
    // Calculate adherence (100% = on budget, lower = over budget)
    final ratio = actualExpenses / plannedExpenses;
    if (ratio <= 1) return 100;
    if (ratio >= 1.5) return 0;
    return ((1.5 - ratio) / 0.5 * 100).clamp(0, 100);
  }

  double _getBudgetAdherenceScore() {
    return getBudgetAdherence();
  }

  /// Get breakdown of all scores
  Map<String, double> getScoreBreakdown() {
    return {
      'savingsRate': _getSavingsRateScore(),
      'debtToIncome': _getDebtToIncomeScore(),
      'emergencyFund': _getEmergencyFundScore(),
      'investmentDiversity': _getInvestmentDiversityScore(),
      'budgetAdherence': _getBudgetAdherenceScore(),
    };
  }

  /// Get raw metrics for display
  Map<String, dynamic> getRawMetrics() {
    return {
      'savingsRate': getSavingsRate(),
      'debtToIncomeRatio': getDebtToIncomeRatio(),
      'emergencyFundMonths': getEmergencyFundMonths(),
      'investmentDiversity': getInvestmentDiversity(),
      'budgetAdherence': getBudgetAdherence(),
    };
  }

  /// Generate personalized recommendations
  List<HealthRecommendation> getRecommendations(AppLocalizations? l10n) {
    final recommendations = <HealthRecommendation>[];
    if (l10n == null) return recommendations;
    
    final breakdown = getScoreBreakdown();
    final raw = getRawMetrics();

    // Savings Rate
    if (breakdown['savingsRate']! < 50) {
      recommendations.add(HealthRecommendation(
        title: l10n.translate('rec_increase_savings'),
        message: l10n.translate('rec_increase_savings_msg').replaceAll('{rate}', (raw['savingsRate'] as double).toStringAsFixed(1)),
        icon: '💰',
        type: RecommendationType.warning,
        priority: 1,
      ));
    } else {
      recommendations.add(HealthRecommendation(
        title: l10n.translate('rec_excellent_savings'),
        message: l10n.translate('rec_excellent_savings_msg').replaceAll('{rate}', (raw['savingsRate'] as double).toStringAsFixed(1)),
        icon: '🌟',
        type: RecommendationType.success,
        priority: 5,
      ));
    }

    // Debt-to-Income
    if (breakdown['debtToIncome']! < 60) {
      recommendations.add(HealthRecommendation(
        title: l10n.translate('rec_reduce_debt'),
        message: l10n.translate('rec_reduce_debt_msg').replaceAll('{ratio}', (raw['debtToIncomeRatio'] as double).toStringAsFixed(1)),
        icon: '⚠️',
        type: RecommendationType.warning,
        priority: 1,
      ));
    }

    // Emergency Fund
    final emergencyMonths = raw['emergencyFundMonths'] as int;
    if (emergencyMonths < 3) {
      recommendations.add(HealthRecommendation(
        title: l10n.translate('rec_emergency_fund'),
        message: l10n.translate('rec_emergency_fund_msg').replaceAll('{months}', emergencyMonths.toString()),
        icon: '🏦',
        type: RecommendationType.action,
        priority: 2,
      ));
    } else if (emergencyMonths >= 6) {
      recommendations.add(HealthRecommendation(
        title: l10n.translate('rec_strong_emergency'),
        message: l10n.translate('rec_strong_emergency_msg').replaceAll('{months}', emergencyMonths.toString()),
        icon: '🛡️',
        type: RecommendationType.success,
        priority: 5,
      ));
    }

    // Investment Diversity
    final diversity = raw['investmentDiversity'] as int;
    if (diversity < 3) {
      recommendations.add(HealthRecommendation(
        title: l10n.translate('rec_diversify_invest'),
        message: l10n.translate('rec_diversify_invest_msg').replaceAll('{count}', diversity.toString()),
        icon: '📊',
        type: RecommendationType.info,
        priority: 3,
      ));
    }

    // Budget Adherence
    if (breakdown['budgetAdherence']! < 70) {
      recommendations.add(HealthRecommendation(
        title: l10n.translate('rec_budget_adherence'),
        message: l10n.translate('rec_budget_adherence_msg'),
        icon: '📝',
        type: RecommendationType.warning,
        priority: 2,
      ));
    }


    // Sort by priority
    recommendations.sort((a, b) => a.priority.compareTo(b.priority));
    
    return recommendations;
  }
}

final financialHealthServiceProvider = Provider<FinancialHealthService>((ref) {
  return FinancialHealthService(ref);
});
