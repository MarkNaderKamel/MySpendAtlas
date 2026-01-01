import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/bybit_transaction.dart';
import '../models/expense_item.dart';
import 'expense_provider.dart';

import '../utils/hive_constants.dart';

/// Provider for managing Bybit card transactions
class BybitTransactionNotifier extends StateNotifier<List<BybitTransaction>> {
  final Ref ref;
  late Box<BybitTransaction> _box;

  BybitTransactionNotifier(this.ref) : super([]) {
    _init();
  }

  void _init() {
    _box = Hive.box<BybitTransaction>(HiveConstants.bybitTransactionBox);
    state = _box.values.toList();
  }

  void loadItems() {
    state = _box.values.toList();
  }

  Future<void> addItem(BybitTransaction item) async {
    await _box.put(item.id, item);
    state = [...state, item];
    
    // Sync to Expenses if 'me' paid
    if (item.paidBy == 'me') {
       _syncToExpenses(item);
    }
  }

  Future<void> updateItem(BybitTransaction item) async {
    await _box.put(item.id, item);
    state = [
      for (final i in state)
        if (i.id == item.id) item else i
    ];

    if (item.paidBy == 'me') {
       _syncToExpenses(item);
    } else {
       // If changed to friend paid, remove expense if exists
       _removeFromExpenses(item.id);
    }
  }

  Future<void> deleteItem(BybitTransaction item) async {
    await _box.delete(item.id);
    state = state.where((i) => i.id != item.id).toList();
    _removeFromExpenses(item.id);
  }

  /// Helper to add or update expense
  void _syncToExpenses(BybitTransaction item) {
    try {
      final expenseId = 'bybit_${item.id}';
      final expense = ExpenseItem(
          id: expenseId,
          date: item.date,
          category: 'Bybit Card', // Ensure this category exists or is handled
          amount: item.amount,
          currency: item.currency,
          isPaid: true,
          notes: 'Bybit: ${item.description}',
          type: 'expense',
          customCategory: 'Bybit',
      );
      
      // Check if exists to update, or add
      final expenses = ref.read(expenseListProvider);
      final exists = expenses.any((e) => e.id == expenseId);
      
      if (exists) {
        ref.read(expenseListProvider.notifier).updateItem(expense);
      } else {
        ref.read(expenseListProvider.notifier).addItem(expense);
      }
    } catch (e) {
      // Ignore sync errors if any
    }
  }

  void _removeFromExpenses(String bybitId) {
     try {
       final expenseId = 'bybit_$bybitId';
       final expenses = ref.read(expenseListProvider);
       final item = expenses.firstWhere((e) => e.id == expenseId, orElse: () => ExpenseItem(id: 'null', date: DateTime.now(), category: '', amount: 0, isPaid: false));
       
       if (item.id != 'null') {
         ref.read(expenseListProvider.notifier).deleteItem(item);
       }
     } catch (_) {}
  }

  /// Mark a transaction as reimbursed
  Future<void> markReimbursed(String id, bool isReimbursed) async {
    final item = state.firstWhere((i) => i.id == id);
    item.isReimbursed = isReimbursed;
    await updateItem(item);
    // Note: Reimbursed doesn't necessarily delete the expense, 
    // it just means you got money back. 
    // You might want to add an 'Income' transaction for reimbursement? 
    // For now, we leave the expense as is, since you DID spend it.
    // The reimbursement is effectively income.
    if (isReimbursed) {
        // Option: Add income? 
        // User didn't strictly ask for this, but let's stick to "deducted from income" part.
    }
  }
}

/// Provider for the list of Bybit transactions
final bybitTransactionListProvider = 
    StateNotifierProvider<BybitTransactionNotifier, List<BybitTransaction>>((ref) {
  return BybitTransactionNotifier(ref);
});

/// Provider for unique friend names (for dropdown suggestions)
final bybitFriendsProvider = Provider<List<String>>((ref) {
  final transactions = ref.watch(bybitTransactionListProvider);
  final friends = transactions
      .where((t) => t.friendName != null && t.friendName!.isNotEmpty)
      .map((t) => t.friendName!)
      .toSet()
      .toList();
  return friends;
});

/// Provider for total amount I owe (my payments not reimbursed)
final myBybitBalanceProvider = Provider<double>((ref) {
  final transactions = ref.watch(bybitTransactionListProvider);
  return transactions
      .where((t) => t.paidBy == 'me' && !t.isReimbursed)
      .fold(0.0, (sum, t) => sum + t.amount);
});

/// Provider for total amount friends owe me
final friendsOweBybitProvider = Provider<Map<String, double>>((ref) {
  final transactions = ref.watch(bybitTransactionListProvider);
  final Map<String, double> owes = {};
  
  for (final t in transactions) {
    if (t.paidBy == 'me' && !t.isReimbursed && t.friendName != null) {
      owes[t.friendName!] = (owes[t.friendName!] ?? 0) + t.amount;
    }
  }
  
  return owes;
});
