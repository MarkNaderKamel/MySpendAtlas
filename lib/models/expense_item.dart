import 'package:hive/hive.dart';

part 'expense_item.g.dart';

@HiveType(typeId: 1)
class ExpenseItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  String category;

  @HiveField(3)
  double amount;

  @HiveField(4)
  bool isPaid;

  @HiveField(5)
  String? notes;

  @HiveField(6)
  List<String> tags;

  @HiveField(7)
  String? customCategory;

  @HiveField(8)
  bool isRecurring;

  @HiveField(9)
  String currency; // e.g. "EGP", "USD"

  @HiveField(10)
  double exchangeRate; // 1.0 if base currency

  @HiveField(11)
  String type; // 'expense' or 'income'

  @HiveField(12)
  String? receiptImagePath; // Optional receipt/image attachment

  ExpenseItem({
    required this.id,
    required this.date,
    required this.category,
    required this.amount,
    required this.isPaid,
    this.notes,
    this.tags = const [],
    this.customCategory,
    this.isRecurring = false,
    this.currency = 'EGP',
    this.exchangeRate = 1.0,
    this.type = 'expense',
    this.receiptImagePath,
  });
}
