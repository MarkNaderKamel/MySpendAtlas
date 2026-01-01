import 'package:hive/hive.dart';

part 'budget_item.g.dart';

@HiveType(typeId: 0)
class BudgetItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String type; // Income, Fixed Expense, Variable Expense

  @HiveField(2)
  String name;

  @HiveField(3)
  Map<int, double> monthlyAmounts; // 1 = Jan, 12 = Dec

  @HiveField(4)
  double annualTotal;

  BudgetItem({
    required this.id,
    required this.type,
    required this.name,
    required this.monthlyAmounts,
    this.annualTotal = 0.0,
  });

  void calculateAnnualTotal() {
    annualTotal = monthlyAmounts.values.fold(0.0, (sum, amount) => sum + amount);
  }
}
