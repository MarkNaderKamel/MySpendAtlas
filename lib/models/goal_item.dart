import 'package:hive/hive.dart';

part 'goal_item.g.dart';

@HiveType(typeId: 6)
class GoalItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String goalName;

  @HiveField(2)
  String source; // University, Platform

  @HiveField(3)
  double totalCost;

  @HiveField(4)
  double amountSavedSoFar;

  @HiveField(5)
  DateTime expectedDate;

  GoalItem({
    required this.id,
    required this.goalName,
    required this.source,
    required this.totalCost,
    required this.amountSavedSoFar,
    required this.expectedDate,
  });

  double get remainingAmount => totalCost - amountSavedSoFar;
  double get progressPercentage => totalCost == 0 ? 0 : (amountSavedSoFar / totalCost) * 100;

  GoalItem copyWith({
    String? id,
    String? goalName,
    String? source,
    double? totalCost,
    double? amountSavedSoFar,
    DateTime? expectedDate,
    DateTime? lastUpdate,
  }) {
    return GoalItem(
      id: id ?? this.id,
      goalName: goalName ?? this.goalName,
      source: source ?? this.source,
      totalCost: totalCost ?? this.totalCost,
      amountSavedSoFar: amountSavedSoFar ?? this.amountSavedSoFar,
      expectedDate: expectedDate ?? this.expectedDate,
    );
  }
}
