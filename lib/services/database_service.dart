import 'package:hive_flutter/hive_flutter.dart';
import '../models/budget_item.dart';
import '../models/expense_item.dart';
import '../models/investment_asset.dart';
import '../models/freelance_project.dart';
import '../models/debt_item.dart';
import '../models/savings_entry.dart';
import '../models/goal_item.dart';
import '../models/net_worth_snapshot.dart';
import '../models/subscription_item.dart';
import '../models/achievement_item.dart';
import '../models/bybit_transaction.dart';
import '../utils/hive_constants.dart';

class DatabaseService {
  Future<void> init() async {
    // Register Adapters
    Hive.registerAdapter(BudgetItemAdapter());
    Hive.registerAdapter(ExpenseItemAdapter());
    Hive.registerAdapter(InvestmentAssetAdapter());
    Hive.registerAdapter(FreelanceProjectAdapter());
    Hive.registerAdapter(DebtItemAdapter());
    Hive.registerAdapter(SavingsEntryAdapter());
    Hive.registerAdapter(GoalItemAdapter());
    Hive.registerAdapter(NetWorthSnapshotAdapter());
    
    // New Feature Adapters
    Hive.registerAdapter(SubscriptionItemAdapter());
    Hive.registerAdapter(AchievementItemAdapter());
    Hive.registerAdapter(UserStatsAdapter());
    Hive.registerAdapter(BybitTransactionAdapter());
    
    // We need to handle potential schema changes if versions mismatch, but for now we assume fresh install or compatible upgrade for dev.

    // Open Boxes
    await Hive.openBox<BudgetItem>(HiveConstants.budgetBox);
    await Hive.openBox<ExpenseItem>(HiveConstants.expenseBox);
    await Hive.openBox<InvestmentAsset>(HiveConstants.investmentBox);
    await Hive.openBox<FreelanceProject>(HiveConstants.freelanceBox);
    await Hive.openBox<DebtItem>(HiveConstants.debtBox);
    await Hive.openBox<SavingsEntry>(HiveConstants.savingsBox);
    await Hive.openBox<GoalItem>(HiveConstants.goalBox);
    await Hive.openBox<NetWorthSnapshot>('net_worth_history');
    
    // New Feature Boxes
    await Hive.openBox<SubscriptionItem>(HiveConstants.subscriptionBox);
    await Hive.openBox<AchievementItem>(HiveConstants.achievementsBox);
    await Hive.openBox<UserStats>(HiveConstants.userStatsBox);
    await Hive.openBox<BybitTransaction>(HiveConstants.bybitTransactionBox);
  }
}
