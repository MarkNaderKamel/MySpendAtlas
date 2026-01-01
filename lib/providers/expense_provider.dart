import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense_item.dart';
import '../repositories/hive_repository.dart';
import '../utils/hive_constants.dart';
import 'package:hive_flutter/hive_flutter.dart';

final expenseRepositoryProvider = Provider<HiveRepository<ExpenseItem>>((ref) {
  final box = Hive.box<ExpenseItem>(HiveConstants.expenseBox);
  return HiveRepository<ExpenseItem>(box);
});

final expenseListProvider = StateNotifierProvider<ExpenseListNotifier, List<ExpenseItem>>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return ExpenseListNotifier(repository);
});

class ExpenseListNotifier extends StateNotifier<List<ExpenseItem>> {
  final HiveRepository<ExpenseItem> _repository;

  ExpenseListNotifier(this._repository) : super([]) {
    loadItems();
  }

  void loadItems() {
    state = _repository.getAll();
  }

  Future<void> addItem(ExpenseItem item) async {
    await _repository.add(item);
    loadItems();
  }

  Future<void> updateItem(ExpenseItem item) async {
    await _repository.update(item);
    loadItems();
  }

  Future<void> deleteItem(ExpenseItem item) async {
    await _repository.delete(item);
    loadItems();
  }
}
