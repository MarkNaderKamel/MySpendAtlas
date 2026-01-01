import 'package:hive/hive.dart';

part 'achievement_item.g.dart';

@HiveType(typeId: 11) // New type ID for achievements
class AchievementItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String iconName;

  @HiveField(4)
  int colorValue;

  @HiveField(5)
  bool isUnlocked;

  @HiveField(6)
  DateTime? unlockedAt;

  @HiveField(7)
  String category; // 'savings', 'budget', 'streak', 'milestone'

  @HiveField(8)
  int points;

  @HiveField(9)
  double? progressValue; // Current progress (for progressive achievements)

  @HiveField(10)
  double? targetValue; // Target to unlock

  AchievementItem({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.colorValue,
    this.isUnlocked = false,
    this.unlockedAt,
    required this.category,
    this.points = 10,
    this.progressValue,
    this.targetValue,
  });

  double get progress {
    if (targetValue == null || targetValue == 0) return isUnlocked ? 1.0 : 0.0;
    return ((progressValue ?? 0) / targetValue!).clamp(0.0, 1.0);
  }
}

/// User stats for gamification
@HiveType(typeId: 12)
class UserStats extends HiveObject {
  @HiveField(0)
  int currentStreak; // Days in a row using app

  @HiveField(1)
  int longestStreak;

  @HiveField(2)
  DateTime? lastActiveDate;

  @HiveField(3)
  int totalPoints;

  @HiveField(4)
  int goalsCompleted;

  @HiveField(5)
  int budgetsCreated;

  @HiveField(6)
  double totalSaved;

  @HiveField(7)
  int transactionsLogged;

  @HiveField(8)
  String level; // 'Beginner', 'Saver', 'Pro', 'Master', 'Legend'

  UserStats({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActiveDate,
    this.totalPoints = 0,
    this.goalsCompleted = 0,
    this.budgetsCreated = 0,
    this.totalSaved = 0.0,
    this.transactionsLogged = 0,
    this.level = 'Beginner',
  });

  /// Update streak on app open
  void updateStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    if (lastActiveDate == null) {
      currentStreak = 1;
    } else {
      final lastDate = DateTime(lastActiveDate!.year, lastActiveDate!.month, lastActiveDate!.day);
      final difference = today.difference(lastDate).inDays;
      
      if (difference == 0) {
        // Same day, no change
      } else if (difference == 1) {
        currentStreak++;
      } else {
        currentStreak = 1; // Reset streak
      }
    }
    
    if (currentStreak > longestStreak) {
      longestStreak = currentStreak;
    }
    
    lastActiveDate = now;
    updateLevel();
  }

  void updateLevel() {
    if (totalPoints >= 10000) {
      level = 'Legend';
    } else if (totalPoints >= 5000) {
      level = 'Master';
    } else if (totalPoints >= 2000) {
      level = 'Pro';
    } else if (totalPoints >= 500) {
      level = 'Saver';
    } else {
      level = 'Beginner';
    }
  }

  void addPoints(int points) {
    totalPoints += points;
    updateLevel();
  }
}
