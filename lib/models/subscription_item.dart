import 'package:hive/hive.dart';

part 'subscription_item.g.dart';

@HiveType(typeId: 10) // New type ID for subscriptions
class SubscriptionItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String currency;

  @HiveField(4)
  String cycle; // 'weekly', 'monthly', 'yearly'

  @HiveField(5)
  DateTime startDate;

  @HiveField(6)
  DateTime? nextDueDate;

  @HiveField(7)
  String category;

  @HiveField(8)
  bool isActive;

  @HiveField(9)
  String? notes;

  @HiveField(10)
  String? iconName; // For custom icon

  @HiveField(11)
  int? colorValue; // For custom color

  @HiveField(12)
  bool reminderEnabled;

  @HiveField(13)
  int reminderDaysBefore; // Days before due date to remind

  SubscriptionItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.cycle,
    required this.startDate,
    this.nextDueDate,
    required this.category,
    this.isActive = true,
    this.notes,
    this.iconName,
    this.colorValue,
    this.reminderEnabled = true,
    this.reminderDaysBefore = 3,
  });

  /// Calculate next due date based on cycle
  DateTime calculateNextDueDate() {
    final now = DateTime.now();
    DateTime next = nextDueDate ?? startDate;
    
    while (next.isBefore(now)) {
      switch (cycle) {
        case 'weekly':
          next = next.add(const Duration(days: 7));
          break;
        case 'monthly':
          next = DateTime(next.year, next.month + 1, next.day);
          break;
        case 'yearly':
          next = DateTime(next.year + 1, next.month, next.day);
          break;
        default:
          next = DateTime(next.year, next.month + 1, next.day);
      }
    }
    return next;
  }

  /// Get monthly cost (normalized)
  double get monthlyCost {
    switch (cycle) {
      case 'weekly':
        return amount * 4.33; // Average weeks per month
      case 'monthly':
        return amount;
      case 'yearly':
        return amount / 12;
      default:
        return amount;
    }
  }

  /// Get yearly cost
  double get yearlyCost {
    switch (cycle) {
      case 'weekly':
        return amount * 52;
      case 'monthly':
        return amount * 12;
      case 'yearly':
        return amount;
      default:
        return amount * 12;
    }
  }

  /// Days until next payment
  int get daysUntilDue {
    final next = calculateNextDueDate();
    return next.difference(DateTime.now()).inDays;
  }

  /// Check if due soon (within reminder period)
  bool get isDueSoon => daysUntilDue <= reminderDaysBefore;

  /// Check if overdue
  bool get isOverdue => daysUntilDue < 0;
}
