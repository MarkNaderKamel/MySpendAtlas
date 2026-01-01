import 'package:hive/hive.dart';

part 'savings_entry.g.dart';

@HiveType(typeId: 5)
class SavingsEntry extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String type; // Bank, Cash, Gold

  @HiveField(4)
  String goal;

  SavingsEntry({
    required this.id,
    required this.date,
    required this.amount,
    required this.type,
    required this.goal,
  });
}
