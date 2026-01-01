import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/achievement_item.dart';
import '../utils/hive_constants.dart';

final gamificationServiceProvider = Provider<GamificationService>((ref) {
  return GamificationService();
});

final userStatsProvider = StateNotifierProvider<UserStatsNotifier, UserStats>((ref) {
  return UserStatsNotifier();
});

final achievementsProvider = StateNotifierProvider<AchievementsNotifier, List<AchievementItem>>((ref) {
  return AchievementsNotifier();
});

/// Provider for total unlocked achievements
final unlockedAchievementsProvider = Provider<int>((ref) {
  final achievements = ref.watch(achievementsProvider);
  return achievements.where((a) => a.isUnlocked).length;
});

class GamificationService {
  /// Default achievements to create for new users
  static List<AchievementItem> get defaultAchievements => [
    // Streak achievements
    AchievementItem(
      id: 'streak_3',
      title: 'Getting Started',
      description: 'Use the app for 3 days in a row',
      iconName: 'local_fire_department',
      colorValue: Colors.orange.value,
      category: 'streak',
      points: 50,
      targetValue: 3,
    ),
    AchievementItem(
      id: 'streak_7',
      title: 'Week Warrior',
      description: 'Use the app for 7 days in a row',
      iconName: 'whatshot',
      colorValue: Colors.deepOrange.value,
      category: 'streak',
      points: 100,
      targetValue: 7,
    ),
    AchievementItem(
      id: 'streak_30',
      title: 'Monthly Master',
      description: 'Use the app for 30 days in a row',
      iconName: 'military_tech',
      colorValue: Colors.amber.value,
      category: 'streak',
      points: 500,
      targetValue: 30,
    ),
    
    // Savings achievements
    AchievementItem(
      id: 'first_goal',
      title: 'Goal Setter',
      description: 'Create your first savings goal',
      iconName: 'flag',
      colorValue: Colors.green.value,
      category: 'milestone',
      points: 25,
    ),
    AchievementItem(
      id: 'goal_completed',
      title: 'Goal Crusher',
      description: 'Complete a savings goal',
      iconName: 'emoji_events',
      colorValue: Colors.amber.value,
      category: 'savings',
      points: 200,
    ),
    AchievementItem(
      id: 'save_1000',
      title: 'Thousand Club',
      description: 'Save a total of 1,000',
      iconName: 'savings',
      colorValue: Colors.teal.value,
      category: 'savings',
      points: 150,
      targetValue: 1000,
    ),
    
    // Budget achievements
    AchievementItem(
      id: 'first_budget',
      title: 'Budget Boss',
      description: 'Create your first budget',
      iconName: 'account_balance_wallet',
      colorValue: Colors.purple.value,
      category: 'budget',
      points: 25,
    ),
    AchievementItem(
      id: 'budget_streak',
      title: 'Budget Master',
      description: 'Stay under budget for 3 months',
      iconName: 'verified',
      colorValue: Colors.indigo.value,
      category: 'budget',
      points: 300,
      targetValue: 3,
    ),
    
    // Transaction achievements
    AchievementItem(
      id: 'log_10',
      title: 'Tracker',
      description: 'Log 10 transactions',
      iconName: 'edit_note',
      colorValue: Colors.blue.value,
      category: 'milestone',
      points: 20,
      targetValue: 10,
    ),
    AchievementItem(
      id: 'log_100',
      title: 'Dedicated Logger',
      description: 'Log 100 transactions',
      iconName: 'history_edu',
      colorValue: Colors.cyan.value,
      category: 'milestone',
      points: 100,
      targetValue: 100,
    ),
    AchievementItem(
      id: 'log_500',
      title: 'Transaction Master',
      description: 'Log 500 transactions',
      iconName: 'auto_awesome',
      colorValue: Colors.pink.value,
      category: 'milestone',
      points: 500,
      targetValue: 500,
    ),
    
    // Special achievements
    AchievementItem(
      id: 'debt_free',
      title: 'Debt Free',
      description: 'Pay off all your debts',
      iconName: 'celebration',
      colorValue: Colors.green.value,
      category: 'milestone',
      points: 1000,
    ),
    AchievementItem(
      id: 'positive_net',
      title: 'In The Green',
      description: 'Achieve positive net worth',
      iconName: 'trending_up',
      colorValue: Colors.lightGreen.value,
      category: 'milestone',
      points: 250,
    ),
  ];

  IconData getIconFromName(String name) {
    final icons = {
      'local_fire_department': Icons.local_fire_department,
      'whatshot': Icons.whatshot,
      'military_tech': Icons.military_tech,
      'flag': Icons.flag,
      'emoji_events': Icons.emoji_events,
      'savings': Icons.savings,
      'account_balance_wallet': Icons.account_balance_wallet,
      'verified': Icons.verified,
      'edit_note': Icons.edit_note,
      'history_edu': Icons.history_edu,
      'auto_awesome': Icons.auto_awesome,
      'celebration': Icons.celebration,
      'trending_up': Icons.trending_up,
    };
    return icons[name] ?? Icons.star;
  }
}

class UserStatsNotifier extends StateNotifier<UserStats> {
  UserStatsNotifier() : super(UserStats()) {
    _loadStats();
  }

  void _loadStats() {
    if (Hive.isBoxOpen(HiveConstants.userStatsBox)) {
      final box = Hive.box<UserStats>(HiveConstants.userStatsBox);
      if (box.isNotEmpty) {
        state = box.getAt(0) ?? UserStats();
      }
    }
  }

  Future<void> _saveStats() async {
    if (Hive.isBoxOpen(HiveConstants.userStatsBox)) {
      final box = Hive.box<UserStats>(HiveConstants.userStatsBox);
      if (box.isEmpty) {
        await box.add(state);
      } else {
        await box.putAt(0, state);
      }
    }
  }

  void recordAppOpen() {
    state.updateStreak();
    _saveStats();
    state = UserStats()
      ..currentStreak = state.currentStreak
      ..longestStreak = state.longestStreak
      ..lastActiveDate = state.lastActiveDate
      ..totalPoints = state.totalPoints
      ..goalsCompleted = state.goalsCompleted
      ..budgetsCreated = state.budgetsCreated
      ..totalSaved = state.totalSaved
      ..transactionsLogged = state.transactionsLogged
      ..level = state.level;
  }

  void addPoints(int points) {
    state.addPoints(points);
    _saveStats();
    state = UserStats()
      ..currentStreak = state.currentStreak
      ..longestStreak = state.longestStreak
      ..lastActiveDate = state.lastActiveDate
      ..totalPoints = state.totalPoints
      ..goalsCompleted = state.goalsCompleted
      ..budgetsCreated = state.budgetsCreated
      ..totalSaved = state.totalSaved
      ..transactionsLogged = state.transactionsLogged
      ..level = state.level;
  }

  void incrementTransactions() {
    state.transactionsLogged++;
    _saveStats();
    state = UserStats()
      ..currentStreak = state.currentStreak
      ..longestStreak = state.longestStreak
      ..lastActiveDate = state.lastActiveDate
      ..totalPoints = state.totalPoints
      ..goalsCompleted = state.goalsCompleted
      ..budgetsCreated = state.budgetsCreated
      ..totalSaved = state.totalSaved
      ..transactionsLogged = state.transactionsLogged
      ..level = state.level;
  }

  void incrementGoalsCompleted() {
    state.goalsCompleted++;
    _saveStats();
  }

  void incrementBudgetsCreated() {
    state.budgetsCreated++;
    _saveStats();
  }

  void addToTotalSaved(double amount) {
    state.totalSaved += amount;
    _saveStats();
  }
}

class AchievementsNotifier extends StateNotifier<List<AchievementItem>> {
  AchievementsNotifier() : super([]) {
    _loadAchievements();
  }

  void _loadAchievements() {
    if (Hive.isBoxOpen(HiveConstants.achievementsBox)) {
      final box = Hive.box<AchievementItem>(HiveConstants.achievementsBox);
      if (box.isEmpty) {
        // Initialize with default achievements
        for (var achievement in GamificationService.defaultAchievements) {
          box.add(achievement);
        }
      }
      state = box.values.toList();
    }
  }

  Future<void> unlockAchievement(String id) async {
    final index = state.indexWhere((a) => a.id == id);
    if (index != -1 && !state[index].isUnlocked) {
      state[index].isUnlocked = true;
      state[index].unlockedAt = DateTime.now();
      await state[index].save();
      state = [...state];
    }
  }

  Future<void> updateProgress(String id, double progress) async {
    final index = state.indexWhere((a) => a.id == id);
    if (index != -1) {
      state[index].progressValue = progress;
      if (state[index].targetValue != null && progress >= state[index].targetValue!) {
        state[index].isUnlocked = true;
        state[index].unlockedAt = DateTime.now();
      }
      await state[index].save();
      state = [...state];
    }
  }

  void checkStreakAchievements(int currentStreak) {
    if (currentStreak >= 3) updateProgress('streak_3', currentStreak.toDouble());
    if (currentStreak >= 7) updateProgress('streak_7', currentStreak.toDouble());
    if (currentStreak >= 30) updateProgress('streak_30', currentStreak.toDouble());
  }

  void checkTransactionAchievements(int count) {
    updateProgress('log_10', count.toDouble());
    updateProgress('log_100', count.toDouble());
    updateProgress('log_500', count.toDouble());
  }

  void checkSavingsAchievements(double totalSaved) {
    updateProgress('save_1000', totalSaved);
  }
}
