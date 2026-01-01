import 'package:hive_flutter/hive_flutter.dart';
import '../models/budget_item.dart';
import '../models/expense_item.dart';
import '../models/investment_asset.dart';
import '../models/goal_item.dart';
import '../utils/hive_constants.dart';

class SeedDataService {
  Future<void> seedData() async {
    final budgetBox = Hive.box<BudgetItem>(HiveConstants.budgetBox);
    if (budgetBox.isEmpty) {
      await budgetBox.add(BudgetItem(
        id: '1',
        type: 'Income',
        name: 'Salary',
        monthlyAmounts: {
          1: 5000, 2: 5000, 3: 5000, 4: 5000, 5: 5000, 6: 5000,
          7: 5000, 8: 5000, 9: 5000, 10: 5000, 11: 5000, 12: 5000
        },
        annualTotal: 60000,
      ));
      await budgetBox.add(BudgetItem(
        id: '2',
        type: 'Fixed Expense',
        name: 'Rent',
        monthlyAmounts: {
          1: 1500, 2: 1500, 3: 1500, 4: 1500, 5: 1500, 6: 1500,
          7: 1500, 8: 1500, 9: 1500, 10: 1500, 11: 1500, 12: 1500
        },
        annualTotal: 18000,
      ));
    }

    final expenseBox = Hive.box<ExpenseItem>(HiveConstants.expenseBox);
    if (expenseBox.isEmpty) {
      await expenseBox.add(ExpenseItem(
        id: '1',
        date: DateTime.now(),
        category: 'Food',
        amount: 150.0,
        isPaid: true,
        notes: 'Lunch',
      ));
      await expenseBox.add(ExpenseItem(
        id: '2',
        date: DateTime.now().subtract(const Duration(days: 2)),
        category: 'Transport',
        amount: 50.0,
        isPaid: true,
      ));
    }
    
    final investmentBox = Hive.box<InvestmentAsset>(HiveConstants.investmentBox);
    if (investmentBox.isEmpty) {
      await investmentBox.add(InvestmentAsset(
        id: '1',
        name: 'BTC',
        type: 'Crypto',
        platform: 'Binance',
        purchaseDate: DateTime(2023, 1, 1),
        unitPriceAtPurchase: 20000,
        quantity: 0.1,
        currentPrice: 40000,
      ));
    }

    final goalBox = Hive.box<GoalItem>(HiveConstants.goalBox);
    if (goalBox.isEmpty) {
      await goalBox.add(GoalItem(
        id: '1',
        goalName: 'New Car',
        source: 'Showroom',
        totalCost: 500000,
        amountSavedSoFar: 150000,
        expectedDate: DateTime(2026, 12, 1),
      ));
    }
  }
}
