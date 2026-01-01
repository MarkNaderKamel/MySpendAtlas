import 'package:hive/hive.dart';

part 'freelance_project.g.dart';

@HiveType(typeId: 3)
class FreelanceProject extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String projectName;

  @HiveField(2)
  String clientName;

  @HiveField(3)
  DateTime startDate;

  @HiveField(4)
  DateTime deliveryDate;

  @HiveField(5)
  double agreedAmount;

  @HiveField(6)
  double advancePayment;

  @HiveField(7)
  String paymentStatus; // In Progress, Paid in Full, etc.

  @HiveField(8)
  String? notes;

  FreelanceProject({
    required this.id,
    required this.projectName,
    required this.clientName,
    required this.startDate,
    required this.deliveryDate,
    required this.agreedAmount,
    required this.advancePayment,
    required this.paymentStatus,
    this.notes,
  });

  double get remainingAmount => agreedAmount - advancePayment;
}
