import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/expense_provider.dart';
import '../providers/budget_provider.dart';
import '../providers/general_providers.dart';
import '../l10n/app_localizations.dart';

/// Represents a smart insight with actionable information
class SmartInsight {
  final String title;
  final String message;
  final InsightType type;
  final IconData icon;
  final Color color;
  final String? actionLabel;
  final double priority; // Lower = more important, shown first

  SmartInsight({
    required this.title,
    required this.message,
    required this.type,
    required this.icon,
    required this.color,
    this.actionLabel,
    required this.priority,
  });
}

enum InsightType { warning, success, info, action, celebration }

class InsightsService {
  final Ref ref;

  InsightsService(this.ref);

  /// Get legacy monthly insights (string format for backward compatibility)
  List<String> getMonthlyInsights() {
    final expenses = ref.read(expenseListProvider);
    final now = DateTime.now();
    final currentMonthExpenses = expenses.where((e) => e.date.month == now.month && e.date.year == now.year);
    final lastMonthExpenses = expenses.where((e) => e.date.month == now.month - 1 && e.date.year == now.year);

    final currentTotal = currentMonthExpenses.fold(0.0, (sum, e) => sum + e.amount);
    final lastTotal = lastMonthExpenses.fold(0.0, (sum, e) => sum + e.amount);

    List<String> insights = [];

    if (lastTotal > 0) {
      final change = ((currentTotal - lastTotal) / lastTotal) * 100;
      if (change > 0) {
        insights.add('Spending is up ${change.toStringAsFixed(1)}% compared to last month.');
      } else {
        insights.add('Great! Spending is down ${change.abs().toStringAsFixed(1)}% compared to last month.');
      }
    }

    if (currentTotal > ref.read(totalAnnualIncomeProvider) / 12) {
      insights.add('Warning: You have exceeded your average monthly income.');
    }

    return insights;
  }

  /// Get enhanced smart insights with rich metadata
  List<SmartInsight> getSmartInsights(BuildContext context) {
    final insights = <SmartInsight>[];
    final localizations = AppLocalizations.of(context);
    if (localizations == null) return insights;
    
    // Add all insight types
    insights.addAll(_getSpendingPatternInsights(localizations));
    insights.addAll(_getBudgetInsights(localizations));
    insights.addAll(_getSavingsInsights(localizations));
    insights.addAll(_getDebtInsights(localizations));
    insights.addAll(_getGoalInsights(localizations));
    insights.addAll(_getIncomeInsights(localizations));
    
    // Sort by priority
    insights.sort((a, b) => a.priority.compareTo(b.priority));
    
    // Return top 5 most important
    return insights.take(5).toList();
  }

  /// Analyze spending patterns
  List<SmartInsight> _getSpendingPatternInsights(AppLocalizations loc) {
    final insights = <SmartInsight>[];
    final expenses = ref.read(expenseListProvider);
    final now = DateTime.now();
    
    // Get current and last month expenses
    final currentMonthExpenses = expenses.where((e) => 
      e.type == 'expense' && 
      e.date.month == now.month && 
      e.date.year == now.year
    ).toList();
    
    final lastMonthExpenses = expenses.where((e) => 
      e.type == 'expense' && 
      e.date.month == now.month - 1 && 
      e.date.year == now.year
    ).toList();
    
    final currentTotal = currentMonthExpenses.fold(0.0, (sum, e) => sum + e.amount);
    final lastTotal = lastMonthExpenses.fold(0.0, (sum, e) => sum + e.amount);
    
    // Month-over-month comparison
    if (lastTotal > 0) {
      final change = ((currentTotal - lastTotal) / lastTotal) * 100;
      
      if (change > 20) {
        insights.add(SmartInsight(
          title: loc.translate('insight_spending_up') ?? 'Spending Up',
          message: (loc.translate('insight_spending_up_msg') ?? 'Spending is up by {rate}%').replaceAll('{rate}', change.toStringAsFixed(0)),
          type: InsightType.warning,
          icon: Icons.trending_up,
          color: Colors.red,
          actionLabel: loc.translate('review_expenses') ?? 'Review Expenses',
          priority: 1,
        ));
      } else if (change < -10) {
        insights.add(SmartInsight(
          title: loc.translate('insight_spending_down') ?? 'Great Improvement',
          message: (loc.translate('insight_spending_down_msg') ?? 'Spending is down by {rate}%').replaceAll('{rate}', change.abs().toStringAsFixed(0)),
          type: InsightType.success,
          icon: Icons.thumb_up,
          color: Colors.green,
          priority: 4,
        ));
      }
    }
    
    // Category analysis - find biggest spending category
    final categoryTotals = <String, double>{};
    for (var e in currentMonthExpenses) {
      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
    }
    
    if (categoryTotals.isNotEmpty && currentTotal > 0) {
      final topCategory = categoryTotals.entries.reduce((a, b) => a.value > b.value ? a : b);
      final percentage = (topCategory.value / currentTotal * 100);
      
      if (percentage > 40) {
        insights.add(SmartInsight(
          title: loc.translate('insight_high_concentration') ?? 'High Concentration',
          message: (loc.translate('insight_high_concentration_msg') ?? 'Category "{category}" consumes {rate}%')
              .replaceAll('{category}', topCategory.key)
              .replaceAll('{rate}', percentage.toStringAsFixed(0)),
          type: InsightType.info,
          icon: Icons.pie_chart,
          color: Colors.orange,
          priority: 3,
        ));
      }
    }
    
    // Weekend vs weekday spending
    double weekendSpending = 0;
    double weekdaySpending = 0;
    
    for (var e in currentMonthExpenses) {
      if (e.date.weekday == DateTime.saturday || e.date.weekday == DateTime.friday) {
        weekendSpending += e.amount;
      } else {
        weekdaySpending += e.amount;
      }
    }
    
    if (weekendSpending > 0 && weekdaySpending > 0) {
      final weekendRatio = weekendSpending / (weekendSpending + weekdaySpending);
      if (weekendRatio > 0.5) {
        insights.add(SmartInsight(
          title: loc.translate('insight_weekend_spending') ?? 'Weekend Spending',
          message: (loc.translate('insight_weekend_spending_msg') ?? '{rate}% on weekends').replaceAll('{rate}', (weekendRatio * 100).toStringAsFixed(0)),
          type: InsightType.info,
          icon: Icons.weekend,
          color: Colors.purple,
          priority: 4,
        ));
      }
    }
    
    return insights;
  }

  /// Budget adherence insights
  List<SmartInsight> _getBudgetInsights(AppLocalizations loc) {
    final insights = <SmartInsight>[];
    final budgetList = ref.read(budgetListProvider);
    final expenses = ref.read(expenseListProvider);
    final now = DateTime.now();
    
    // Get planned vs actual
    double plannedExpenses = 0;
    for (var b in budgetList) {
      if (b.type != 'Income') {
        plannedExpenses += b.monthlyAmounts[now.month] ?? 0;
      }
    }
    
    if (plannedExpenses == 0) return insights;
    
    final actualExpenses = expenses
        .where((e) => e.type == 'expense' && e.date.month == now.month && e.date.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);
    
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final expectedSpendingByNow = plannedExpenses * (now.day / daysInMonth);
    
    if (actualExpenses > expectedSpendingByNow * 1.2) {
      final overBy = ((actualExpenses / expectedSpendingByNow) - 1) * 100;
      insights.add(SmartInsight(
        title: loc.translate('insight_budget_over') ?? 'Budget Exceeded',
        message: (loc.translate('insight_budget_over_msg') ?? 'Exceeded by {rate}%').replaceAll('{rate}', overBy.toStringAsFixed(0)),
        type: InsightType.warning,
        icon: Icons.warning_amber,
        color: Colors.orange,
        actionLabel: loc.translate('review_budget') ?? 'Review Budget',
        priority: 2,
      ));
    } else if (actualExpenses < expectedSpendingByNow * 0.8) {
      insights.add(SmartInsight(
        title: loc.translate('insight_budget_ok') ?? 'Budget on Track',
        message: loc.translate('insight_budget_ok_msg') ?? 'You are on track!',
        type: InsightType.success,
        icon: Icons.check_circle,
        color: Colors.green,
        priority: 5,
      ));
    }
    
    return insights;
  }

  /// Savings insights
  List<SmartInsight> _getSavingsInsights(AppLocalizations loc) {
    final insights = <SmartInsight>[];
    final savings = ref.read(savingsListProvider);
    final expenses = ref.read(expenseListProvider);
    final now = DateTime.now();
    
    // Calculate savings rate
    final monthlyIncome = expenses
        .where((e) => e.type == 'income' && e.date.month == now.month && e.date.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);
    
    final monthlyExpenses = expenses
        .where((e) => e.type == 'expense' && e.date.month == now.month && e.date.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);
    
    if (monthlyIncome > 0) {
      final savingsRate = (monthlyIncome - monthlyExpenses) / monthlyIncome * 100;
      
      if (savingsRate < 10) {
        insights.add(SmartInsight(
          title: loc.translate('insight_savings_low') ?? 'Low Savings Rate',
          message: (loc.translate('insight_savings_low_msg') ?? 'Only {rate}%').replaceAll('{rate}', savingsRate.toStringAsFixed(0)),
          type: InsightType.warning,
          icon: Icons.savings,
          color: Colors.orange,
          actionLabel: loc.translate('savings_plan') ?? 'Savings Plan',
          priority: 2,
        ));
      } else if (savingsRate >= 30) {
        insights.add(SmartInsight(
          title: loc.translate('insight_savings_high') ?? 'Great Savings!',
          message: (loc.translate('insight_savings_high_msg') ?? '{rate}% savings rate').replaceAll('{rate}', savingsRate.toStringAsFixed(0)),
          type: InsightType.celebration,
          icon: Icons.celebration,
          color: Colors.green,
          priority: 5,
        ));
      }
    }
    
    // Emergency fund check
    final totalSavings = savings.fold(0.0, (sum, s) => sum + s.amount);
    final avgMonthlyExpense = monthlyExpenses > 0 ? monthlyExpenses : 5000; // Default estimate
    final monthsCovered = totalSavings / avgMonthlyExpense;
    
    if (monthsCovered < 3) {
      insights.add(SmartInsight(
        title: loc.translate('insight_emergency_weak') ?? 'Weak Emergency Fund',
        message: (loc.translate('insight_emergency_weak_msg') ?? 'Covers only {months} months').replaceAll('{months}', monthsCovered.toStringAsFixed(1)),
        type: InsightType.action,
        icon: Icons.shield,
        color: Colors.red,
        actionLabel: loc.translate('start_saving') ?? 'Start Saving',
        priority: 1,
      ));
    }
    
    return insights;
  }

  /// Debt insights
  List<SmartInsight> _getDebtInsights(AppLocalizations loc) {
    final insights = <SmartInsight>[];
    final debts = ref.read(debtListProvider);
    final now = DateTime.now();
    
    // Check for overdue debts
    final overdueDebts = debts.where((d) => 
      d.remainingAmount > 0 && 
      d.dueDate.isBefore(now)
    ).toList();
    
    if (overdueDebts.isNotEmpty) {
      final totalOverdue = overdueDebts.fold(0.0, (sum, d) => sum + d.remainingAmount);
      insights.add(SmartInsight(
        title: loc.translate('insight_overdue_debt') ?? 'Overdue Debts!',
        message: (loc.translate('insight_overdue_debt_msg') ?? '{count} debts totaling {amount}')
            .replaceAll('{count}', overdueDebts.length.toString())
            .replaceAll('{amount}', totalOverdue.toStringAsFixed(0)),
        type: InsightType.warning,
        icon: Icons.error,
        color: Colors.red,
        actionLabel: loc.translate('pay_now') ?? 'Pay Now',
        priority: 0, // Highest priority
      ));
    }
    
    // Check for upcoming debts (due within 7 days)
    final upcomingDebts = debts.where((d) => 
      d.remainingAmount > 0 && 
      d.dueDate.isAfter(now) &&
      d.dueDate.difference(now).inDays <= 7
    ).toList();
    
    if (upcomingDebts.isNotEmpty) {
      insights.add(SmartInsight(
        title: loc.translate('insight_upcoming_debt') ?? 'Upcoming Debts',
        message: (loc.translate('insight_upcoming_debt_msg') ?? '{count} debts due within a week').replaceAll('{count}', upcomingDebts.length.toString()),
        type: InsightType.info,
        icon: Icons.schedule,
        color: Colors.orange,
        priority: 2,
      ));
    }
    
    // Celebrate if all debts are paid
    if (debts.isNotEmpty && debts.every((d) => d.remainingAmount <= 0)) {
      insights.add(SmartInsight(
        title: loc.translate('insight_debt_free') ?? 'Debt Free!',
        message: loc.translate('insight_debt_free_msg') ?? 'Congratulations!',
        type: InsightType.celebration,
        icon: Icons.celebration,
        color: Colors.green,
        priority: 5,
      ));
    }
    
    return insights;
  }

  /// Goal progress insights
  List<SmartInsight> _getGoalInsights(AppLocalizations loc) {
    final insights = <SmartInsight>[];
    final goals = ref.read(goalListProvider);
    final now = DateTime.now();
    
    for (var goal in goals) {
      // Check for milestones
      final progress = goal.progressPercentage;
      
      if (progress >= 75 && progress < 100) {
        insights.add(SmartInsight(
          title: loc.translate('insight_goal_near') ?? 'Goal Near!',
          message: (loc.translate('insight_goal_near_msg') ?? '"{goal}" reached {rate}%')
              .replaceAll('{goal}', goal.goalName)
              .replaceAll('{rate}', progress.toStringAsFixed(0)),
          type: InsightType.celebration,
          icon: Icons.flag,
          color: Colors.blue,
          priority: 3,
        ));
      }
      
      // Check if goal is at risk (behind schedule)
      if (goal.expectedDate.isAfter(now)) {
        final totalDays = goal.expectedDate.difference(DateTime(goal.expectedDate.year - 1, goal.expectedDate.month, goal.expectedDate.day)).inDays;
        final daysRemaining = goal.expectedDate.difference(now).inDays;
        final expectedProgress = ((totalDays - daysRemaining) / totalDays) * 100;
        
        if (progress < expectedProgress - 20) {
          insights.add(SmartInsight(
            title: loc.translate('insight_goal_behind') ?? 'Goal Behind',
            message: (loc.translate('insight_goal_behind_msg') ?? '"{goal}" is behind schedule')
                .replaceAll('{goal}', goal.goalName),
            type: InsightType.warning,
            icon: Icons.timeline,
            color: Colors.orange,
            actionLabel: loc.translate('deposit_now') ?? 'Deposit Now',
            priority: 3,
          ));
          break; // Only show one goal warning
        }
      }
    }
    
    return insights;
  }

  /// Income trend insights (especially for freelancers)
  List<SmartInsight> _getIncomeInsights(AppLocalizations loc) {
    final insights = <SmartInsight>[];
    final expenses = ref.read(expenseListProvider);
    final now = DateTime.now();
    
    // Compare last 3 months of income
    final incomes = <int, double>{};
    
    for (int i = 0; i < 3; i++) {
      final month = now.month - i;
      final year = month <= 0 ? now.year - 1 : now.year;
      final adjustedMonth = month <= 0 ? month + 12 : month;
      
      final monthIncome = expenses
          .where((e) => e.type == 'income' && e.date.month == adjustedMonth && e.date.year == year)
          .fold(0.0, (sum, e) => sum + e.amount);
      
      incomes[i] = monthIncome;
    }
    
    // Check for income volatility
    if (incomes[0]! > 0 && incomes[1]! > 0 && incomes[2]! > 0) {
      final avg = (incomes[0]! + incomes[1]! + incomes[2]!) / 3;
      final variance = incomes.values.map((v) => (v - avg).abs()).reduce((a, b) => a + b) / 3;
      final volatility = variance / avg * 100;
      
      if (volatility > 30) {
        insights.add(SmartInsight(
          title: loc.translate('insight_income_volatile') ?? 'Volatile Income',
          message: (loc.translate('insight_income_volatile_msg') ?? 'Income varies by {rate}%')
              .replaceAll('{rate}', volatility.toStringAsFixed(0)),
          type: InsightType.info,
          icon: Icons.show_chart,
          color: Colors.purple,
          priority: 3,
        ));
      }
    }
    
    // Check if income dropped significantly
    if (incomes[0]! > 0 && incomes[1]! > 0) {
      final change = ((incomes[0]! - incomes[1]!) / incomes[1]!) * 100;
      
      if (change < -20) {
        insights.add(SmartInsight(
          title: loc.translate('insight_income_drop') ?? 'Income Drop',
          message: (loc.translate('insight_income_drop_msg') ?? 'Income dropped by {rate}%')
              .replaceAll('{rate}', change.abs().toStringAsFixed(0)),
          type: InsightType.warning,
          icon: Icons.trending_down,
          color: Colors.red,
          priority: 2,
        ));
      }
    }
    
    return insights;
  }
}

final insightsServiceProvider = Provider<InsightsService>((ref) => InsightsService(ref));
