import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense_item.dart';
import '../providers/expense_provider.dart';

final forecastingServiceProvider = Provider<ForecastingService>((ref) {
  return ForecastingService(ref);
});

/// Provider for 7-day forecast
final weeklyForecastProvider = Provider<List<ForecastPoint>>((ref) {
  final service = ref.watch(forecastingServiceProvider);
  final expenses = ref.watch(expenseListProvider);
  return service.generateForecast(expenses, 7);
});

/// Provider for 30-day forecast
final monthlyForecastProvider = Provider<List<ForecastPoint>>((ref) {
  final service = ref.watch(forecastingServiceProvider);
  final expenses = ref.watch(expenseListProvider);
  return service.generateForecast(expenses, 30);
});

/// Provider for predicted balance warning
final balanceWarningProvider = Provider<String?>((ref) {
  final forecast = ref.watch(weeklyForecastProvider);
  for (var point in forecast) {
    if (point.predictedBalance < 0) {
      return 'Warning: Balance may go negative in ${point.daysFromNow} days';
    }
  }
  return null;
});

class ForecastPoint {
  final DateTime date;
  final double predictedExpense;
  final double predictedIncome;
  final double predictedBalance;
  final int daysFromNow;

  ForecastPoint({
    required this.date,
    required this.predictedExpense,
    required this.predictedIncome,
    required this.predictedBalance,
    required this.daysFromNow,
  });
}

class ForecastingService {
  final Ref _ref;

  ForecastingService(this._ref);

  /// Generate cash flow forecast for next N days
  List<ForecastPoint> generateForecast(List<ExpenseItem> expenses, int days) {
    final now = DateTime.now();
    final forecast = <ForecastPoint>[];
    
    // Calculate daily averages from historical data
    final dailyAvgExpense = _calculateDailyAverage(expenses, 'expense');
    final dailyAvgIncome = _calculateDailyAverage(expenses, 'income');
    
    // Get current balance (simplified - sum of income - expenses)
    double currentBalance = _calculateCurrentBalance(expenses);
    
    // Get day-of-week patterns
    final weekdayPatterns = _analyzeWeekdayPatterns(expenses);
    
    for (int i = 1; i <= days; i++) {
      final forecastDate = now.add(Duration(days: i));
      final weekday = forecastDate.weekday;
      
      // Apply weekday pattern multiplier
      final multiplier = weekdayPatterns[weekday] ?? 1.0;
      
      final predictedExpense = dailyAvgExpense * multiplier;
      final predictedIncome = i % 30 == 0 ? dailyAvgIncome * 30 : 0; // Monthly income assumption
      
      currentBalance = currentBalance + predictedIncome - predictedExpense;
      
      forecast.add(ForecastPoint(
        date: forecastDate,
        predictedExpense: predictedExpense.toDouble(),
        predictedIncome: predictedIncome.toDouble(),
        predictedBalance: currentBalance.toDouble(),
        daysFromNow: i,
      ));
    }
    
    return forecast;
  }

  /// Calculate daily average for a transaction type
  double _calculateDailyAverage(List<ExpenseItem> expenses, String type) {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    
    final filtered = expenses.where((e) => 
      e.type == type && 
      e.date.isAfter(thirtyDaysAgo) &&
      e.date.isBefore(now)
    ).toList();
    
    if (filtered.isEmpty) return type == 'expense' ? 100.0 : 0.0; // Default estimates
    
    final total = filtered.fold(0.0, (sum, e) => sum + e.amount);
    return total / 30;
  }

  /// Calculate current balance
  double _calculateCurrentBalance(List<ExpenseItem> expenses) {
    double balance = 0;
    for (var e in expenses) {
      if (e.type == 'income') {
        balance += e.amount;
      } else {
        balance -= e.amount;
      }
    }
    return balance;
  }

  /// Analyze spending patterns by day of week
  Map<int, double> _analyzeWeekdayPatterns(List<ExpenseItem> expenses) {
    final Map<int, List<double>> weekdayAmounts = {};
    
    for (var i = 1; i <= 7; i++) {
      weekdayAmounts[i] = [];
    }
    
    for (var e in expenses.where((e) => e.type == 'expense')) {
      final weekday = e.date.weekday;
      weekdayAmounts[weekday]?.add(e.amount);
    }
    
    // Calculate average for each weekday
    final Map<int, double> patterns = {};
    double overallAvg = 0;
    int count = 0;
    
    weekdayAmounts.forEach((day, amounts) {
      if (amounts.isNotEmpty) {
        final avg = amounts.fold(0.0, (s, a) => s + a) / amounts.length;
        patterns[day] = avg;
        overallAvg += avg;
        count++;
      }
    });
    
    if (count > 0) {
      overallAvg /= count;
    } else {
      return {for (var i = 1; i <= 7; i++) i: 1.0};
    }
    
    // Convert to multipliers
    final multipliers = <int, double>{};
    patterns.forEach((day, avg) {
      multipliers[day] = overallAvg > 0 ? avg / overallAvg : 1.0;
    });
    
    return multipliers;
  }

  /// Get spending insights based on patterns
  List<String> getInsights(List<ExpenseItem> expenses) {
    final insights = <String>[];
    
    // Compare this month vs last month
    final now = DateTime.now();
    final thisMonth = expenses.where((e) => 
      e.type == 'expense' && e.date.month == now.month && e.date.year == now.year
    ).fold(0.0, (s, e) => s + e.amount);
    
    final lastMonth = expenses.where((e) => 
      e.type == 'expense' && 
      e.date.month == (now.month == 1 ? 12 : now.month - 1) &&
      e.date.year == (now.month == 1 ? now.year - 1 : now.year)
    ).fold(0.0, (s, e) => s + e.amount);
    
    if (lastMonth > 0) {
      final change = ((thisMonth - lastMonth) / lastMonth * 100).round();
      if (change > 10) {
        insights.add('📈 Spending is up ${change}% this month compared to last month');
      } else if (change < -10) {
        insights.add('📉 Great job! Spending is down ${change.abs()}% this month');
      }
    }
    
    // Find biggest spending category this month
    final categoryTotals = <String, double>{};
    for (var e in expenses.where((e) => 
      e.type == 'expense' && e.date.month == now.month && e.date.year == now.year
    )) {
      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
    }
    
    if (categoryTotals.isNotEmpty) {
      final sorted = categoryTotals.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final top = sorted.first;
      insights.add('💸 "${top.key}" is your biggest expense this month at ${top.value.toStringAsFixed(0)}');
    }
    
    return insights;
  }
}
