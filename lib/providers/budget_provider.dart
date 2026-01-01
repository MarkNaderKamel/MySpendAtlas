import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/budget_item.dart';
import '../repositories/hive_repository.dart';
import '../utils/hive_constants.dart';
import 'package:hive_flutter/hive_flutter.dart';

final budgetRepositoryProvider = Provider<HiveRepository<BudgetItem>>((ref) {
  final box = Hive.box<BudgetItem>(HiveConstants.budgetBox);
  return HiveRepository<BudgetItem>(box);
});

final budgetListProvider = StateNotifierProvider<BudgetListNotifier, List<BudgetItem>>((ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return BudgetListNotifier(repository);
});

class BudgetListNotifier extends StateNotifier<List<BudgetItem>> {
  final HiveRepository<BudgetItem> _repository;

  BudgetListNotifier(this._repository) : super([]) {
    loadItems();
  }

  void loadItems() {
    state = _repository.getAll();
  }

  Future<void> addItem(BudgetItem item) async {
    item.calculateAnnualTotal();
    await _repository.add(item);
    loadItems();
  }

  Future<void> updateItem(BudgetItem item) async {
    item.calculateAnnualTotal();
    await _repository.update(item);
    loadItems();
  }

  Future<void> deleteItem(BudgetItem item) async {
    await _repository.delete(item);
    loadItems();
  }
}

// Derived Providers for Dashboard
final totalAnnualIncomeProvider = Provider<double>((ref) {
  final items = ref.watch(budgetListProvider);
  return items
      .where((item) => item.type == 'Income')
      .fold(0.0, (sum, item) => sum + item.annualTotal);
});

final totalAnnualExpensesProvider = Provider<double>((ref) {
  final items = ref.watch(budgetListProvider);
  return items
      .where((item) => item.type != 'Income') // Fixed & Variable
      .fold(0.0, (sum, item) => sum + item.annualTotal);
});

final netSavingsProvider = Provider<double>((ref) {
  final income = ref.watch(totalAnnualIncomeProvider);
  final expenses = ref.watch(totalAnnualExpensesProvider);
  return income - expenses;
});
