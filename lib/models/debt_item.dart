import 'package:hive/hive.dart';

part 'debt_item.g.dart';

@HiveType(typeId: 4)
class DebtItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String creditor;

  @HiveField(2)
  String reason;

  @HiveField(3)
  double originalAmount;

  @HiveField(4)
  double amountPaid;

  @HiveField(5)
  DateTime dueDate;

  @HiveField(6)
  String status; // Active, Overdue, Paid

  @HiveField(8)
  double interestRate;

  @HiveField(9)
  String currency;

  DebtItem({
    required this.id,
    required this.creditor,
    required this.reason,
    required this.originalAmount,
    required this.amountPaid,
    required this.dueDate,
    required this.status,
    this.currency = 'EGP',
    this.interestRate = 0.0,
  });

  double get remainingAmount => originalAmount - amountPaid;
}
