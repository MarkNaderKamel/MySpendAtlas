import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'general_providers.dart';
import 'expense_provider.dart';
import '../services/currency_service.dart';

final dashboardMetricsProvider = Provider<Map<String, double>>((ref) {
  final expensesList = ref.watch(expenseListProvider);
  final currencyService = ref.watch(currencyServiceProvider);
  final now = DateTime.now();
  final currentMonth = now.month;
  final currentYear = now.year;
  
  // Filter expenses for current month
  final currentMonthExpenses = expensesList.where((e) => 
    e.date.year == currentYear && e.date.month == currentMonth
  ).toList();
  
  // Calculate previous month's carryover
  final prevMonth = currentMonth == 1 ? 12 : currentMonth - 1;
  final prevYear = currentMonth == 1 ? currentYear - 1 : currentYear;
  
  final prevMonthExpenses = expensesList.where((e) => 
    e.date.year == prevYear && e.date.month == prevMonth
  ).toList();
  
  // Calculate totals for current month (all converted to EGP)
  double totalIncome = 0;
  double totalExpenses = 0;
  
  for (var item in currentMonthExpenses) {
    // Convert amount to EGP using exchange rate
    final amountInEGP = currencyService.convertToEGP(item.amount, item.currency);
    
    if (item.type == 'income') {
      totalIncome += amountInEGP;
    } else {
      totalExpenses += amountInEGP;
    }
  }
  
  // Calculate previous month's savings (carryover) - also in EGP
  double prevIncome = 0;
  double prevExpenses = 0;
  
  for (var item in prevMonthExpenses) {
    final amountInEGP = currencyService.convertToEGP(item.amount, item.currency);
    
    if (item.type == 'income') {
      prevIncome += amountInEGP;
    } else {
      prevExpenses += amountInEGP;
    }
  }
  
  // Carryover is the surplus from previous month (only positive values carry over)
  final carryover = (prevIncome - prevExpenses).clamp(0.0, double.infinity);

  final netSavings = totalIncome - totalExpenses;

  // Investments (assume already in their configured currency)
  final investments = ref.watch(investmentListProvider);
  final totalInvestments = investments.fold(0.0, (sum, item) => sum + item.currentValue);

  // Debts (assume in EGP or need conversion)
  final debts = ref.watch(debtListProvider);
  final totalDebts = debts.fold(0.0, (sum, item) => sum + item.remainingAmount);

  return {
    'totalIncome': totalIncome,
    'totalExpenses': totalExpenses,
    'netSavings': netSavings,
    'totalInvestments': totalInvestments,
    'totalDebts': totalDebts,
    'carryover': carryover,
    'availableBalance': totalIncome + carryover - totalExpenses,
  };
});

