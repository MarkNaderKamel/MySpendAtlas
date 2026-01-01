import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/subscription_item.dart';
import '../repositories/hive_repository.dart';
import '../utils/hive_constants.dart';
import 'package:hive_flutter/hive_flutter.dart';

final subscriptionRepositoryProvider = Provider<HiveRepository<SubscriptionItem>>((ref) {
  final box = Hive.box<SubscriptionItem>(HiveConstants.subscriptionBox);
  return HiveRepository<SubscriptionItem>(box);
});

final subscriptionListProvider = StateNotifierProvider<SubscriptionListNotifier, List<SubscriptionItem>>((ref) {
  final repository = ref.watch(subscriptionRepositoryProvider);
  return SubscriptionListNotifier(repository);
});

/// Provider for total monthly subscription cost
final monthlySubscriptionCostProvider = Provider<double>((ref) {
  final subscriptions = ref.watch(subscriptionListProvider);
  return subscriptions
      .where((s) => s.isActive)
      .fold(0.0, (sum, s) => sum + s.monthlyCost);
});

/// Provider for total yearly subscription cost
final yearlySubscriptionCostProvider = Provider<double>((ref) {
  final subscriptions = ref.watch(subscriptionListProvider);
  return subscriptions
      .where((s) => s.isActive)
      .fold(0.0, (sum, s) => sum + s.yearlyCost);
});

/// Provider for subscriptions due soon
final upcomingSubscriptionsProvider = Provider<List<SubscriptionItem>>((ref) {
  final subscriptions = ref.watch(subscriptionListProvider);
  return subscriptions
      .where((s) => s.isActive && s.daysUntilDue <= 7)
      .toList()
    ..sort((a, b) => a.daysUntilDue.compareTo(b.daysUntilDue));
});

class SubscriptionListNotifier extends StateNotifier<List<SubscriptionItem>> {
  final HiveRepository<SubscriptionItem> _repository;

  SubscriptionListNotifier(this._repository) : super([]) {
    loadItems();
  }

  void loadItems() {
    state = _repository.getAll();
  }

  Future<void> addItem(SubscriptionItem item) async {
    // Calculate initial next due date
    item.nextDueDate = item.calculateNextDueDate();
    await _repository.add(item);
    loadItems();
  }

  Future<void> updateItem(SubscriptionItem item) async {
    item.nextDueDate = item.calculateNextDueDate();
    await _repository.update(item);
    loadItems();
  }

  Future<void> deleteItem(SubscriptionItem item) async {
    await _repository.delete(item);
    loadItems();
  }

  Future<void> toggleActive(SubscriptionItem item) async {
    item.isActive = !item.isActive;
    await _repository.update(item);
    loadItems();
  }

  /// Detect subscriptions from recurring expenses
  List<Map<String, dynamic>> detectFromExpenses(List<dynamic> expenses) {
    final Map<String, List<dynamic>> grouped = {};
    
    // Group recurring expenses by category
    for (var e in expenses) {
      if (e.isRecurring) {
        final key = e.category;
        grouped.putIfAbsent(key, () => []).add(e);
      }
    }
    
    // Find patterns
    final detected = <Map<String, dynamic>>[];
    grouped.forEach((category, items) {
      if (items.length >= 2) {
        // Sort by date
        items.sort((a, b) => a.date.compareTo(b.date));
        
        // Calculate average interval
        double totalDays = 0;
        for (int i = 1; i < items.length; i++) {
          totalDays += items[i].date.difference(items[i-1].date).inDays;
        }
        final avgDays = totalDays / (items.length - 1);
        
        // Determine cycle
        String cycle;
        if (avgDays <= 10) {
          cycle = 'weekly';
        } else if (avgDays <= 35) {
          cycle = 'monthly';
        } else {
          cycle = 'yearly';
        }
        
        // Calculate average amount
        final avgAmount = items.fold(0.0, (sum, e) => sum + e.amount) / items.length;
        
        detected.add({
          'name': category,
          'amount': avgAmount,
          'cycle': cycle,
          'category': category,
          'currency': items.first.currency,
        });
      }
    });
    
    return detected;
  }
}
