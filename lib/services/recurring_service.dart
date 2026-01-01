import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense_item.dart';
import '../utils/hive_constants.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'notification_service.dart';

import '../l10n/app_localizations.dart';

class RecurringService {
  Future<void> checkAndGenerateRecurringItems(AppLocalizations? l10n) async {
    final prefs = await SharedPreferences.getInstance();
    final lastRunMonth = prefs.getInt('last_recurring_run_month') ?? 0;
    final now = DateTime.now();
    final currentMonth = now.month;

    if (currentMonth != lastRunMonth) {
      await _generateRecurrings(now, l10n);
      await prefs.setInt('last_recurring_run_month', currentMonth);
    }
  }

  Future<void> _generateRecurrings(DateTime date, AppLocalizations? l10n) async {
    final expenseBox = Hive.box<ExpenseItem>(HiveConstants.expenseBox);
    final recurrings = expenseBox.values.where((e) => e.isRecurring).toList();

    for (var i = 0; i < recurrings.length; i++) {
      final item = recurrings[i];
      // Check if we already have an entry for this month to avoid dups
      // Keying by "Recurring: OriginalName" or similar could be better, but simple check for now:
      final exists = expenseBox.values.any((e) => 
        e.category == item.category && 
        e.amount == item.amount &&
        e.date.month == date.month &&
        e.date.year == date.year
      );

      if (!exists) {
        // Calculate due date (same day of current month)
        // Handle edge cases like Feb 30 -> Feb 28/29
        int targetDay = item.date.day;
        int maxDays = DateTime(date.year, date.month + 1, 0).day;
        if (targetDay > maxDays) targetDay = maxDays;
        
        final dueDate = DateTime(date.year, date.month, targetDay);

        final autoBillText = l10n?.translate('auto_bill') ?? 'Auto Bill';

        final newItem = ExpenseItem(
          id: '${DateTime.now().microsecondsSinceEpoch}_$i', // unique id
          date: dueDate, 
          category: item.category,
          amount: item.amount,
          isPaid: false, // Default to unpaid
          isRecurring: false, // Child item is not recurring itself
          notes: '$autoBillText: ${item.notes ?? ""}',
          currency: item.currency,
          tags: item.tags,
        );
        await expenseBox.add(newItem);
        
        // Schedule Notification if due date is in the future
        if (dueDate.isAfter(DateTime.now())) {
             final notifService = NotificationService(); // Better to pass via provider, but creating implies simple service
             // We will assume basic usage or use a callback mechanism.
             // simpler: Just ignore notification here and rely on the daily check we will implement.
        }
      }
    }
  }
}

final recurringServiceProvider = Provider<RecurringService>((ref) => RecurringService());
