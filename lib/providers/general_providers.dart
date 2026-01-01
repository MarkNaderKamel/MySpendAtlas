import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/investment_asset.dart';
import '../models/freelance_project.dart';
import '../models/debt_item.dart';
import '../models/savings_entry.dart';
import '../models/goal_item.dart';
// import '../services/ai_service.dart'; // Deleted
import '../repositories/hive_repository.dart';
import '../utils/hive_constants.dart';

// --- Navigation ---
final mainScreenIndexProvider = StateProvider<int>((ref) => 0);

// --- Investment ---
final investmentRepositoryProvider = Provider<HiveRepository<InvestmentAsset>>((ref) {
  return HiveRepository(Hive.box<InvestmentAsset>(HiveConstants.investmentBox));
});

final investmentListProvider = StateNotifierProvider<GenericListNotifier<InvestmentAsset>, List<InvestmentAsset>>((ref) {
  return GenericListNotifier(ref.watch(investmentRepositoryProvider));
});

// --- Freelance ---
final freelanceRepositoryProvider = Provider<HiveRepository<FreelanceProject>>((ref) {
  return HiveRepository(Hive.box<FreelanceProject>(HiveConstants.freelanceBox));
});

final freelanceListProvider = StateNotifierProvider<GenericListNotifier<FreelanceProject>, List<FreelanceProject>>((ref) {
  return GenericListNotifier(ref.watch(freelanceRepositoryProvider));
});

// --- Debts ---
final debtRepositoryProvider = Provider<HiveRepository<DebtItem>>((ref) {
  return HiveRepository(Hive.box<DebtItem>(HiveConstants.debtBox));
});

final debtListProvider = StateNotifierProvider<GenericListNotifier<DebtItem>, List<DebtItem>>((ref) {
  return GenericListNotifier(ref.watch(debtRepositoryProvider));
});

// --- Savings ---
final savingsRepositoryProvider = Provider<HiveRepository<SavingsEntry>>((ref) {
  return HiveRepository(Hive.box<SavingsEntry>(HiveConstants.savingsBox));
});

final savingsListProvider = StateNotifierProvider<GenericListNotifier<SavingsEntry>, List<SavingsEntry>>((ref) {
  return GenericListNotifier(ref.watch(savingsRepositoryProvider));
});

// --- Goals ---
final goalRepositoryProvider = Provider<HiveRepository<GoalItem>>((ref) {
  return HiveRepository(Hive.box<GoalItem>(HiveConstants.goalBox));
});

final goalListProvider = StateNotifierProvider<GenericListNotifier<GoalItem>, List<GoalItem>>((ref) {
  return GenericListNotifier(ref.watch(goalRepositoryProvider));
});

// AI
// final aiServiceProvider = Provider<AIService>((ref) => AIService());

// --- Generic Notifier ---
class GenericListNotifier<T extends HiveObject> extends StateNotifier<List<T>> {
  final HiveRepository<T> _repository;

  GenericListNotifier(this._repository) : super([]) {
    loadItems();
  }

  void loadItems() {
    state = _repository.getAll();
  }

  Future<void> addItem(T item) async {
    await _repository.add(item);
    loadItems();
  }

  Future<void> updateItem(T item) async {
    await _repository.update(item);
    loadItems();
  }

  Future<void> deleteItem(T item) async {
    await _repository.delete(item);
    loadItems();
  }
}
