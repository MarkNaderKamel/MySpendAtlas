import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense_item.dart';
import '../models/freelance_project.dart';
import '../models/debt_item.dart';
import '../models/goal_item.dart';
import '../providers/expense_provider.dart';

final universalTransactionServiceProvider = Provider<UniversalTransactionService>((ref) {
  return UniversalTransactionService(ref);
});

class UniversalTransactionService {
  final Ref _ref;

  UniversalTransactionService(this._ref);

  void logFreelanceIncome(FreelanceProject project, {double? amountOverride}) {
    // if (project.paymentStatus != 'Paid' && project.paymentStatus != 'Completed') return; // Allow partial payments

    final expenseNotifier = _ref.read(expenseListProvider.notifier);
    
    final transaction = ExpenseItem(
      id: 'freelance_${project.id}_${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      category: 'Freelance',
      amount: amountOverride ?? project.agreedAmount, 
      isPaid: true,
      notes: 'Freelance: ${project.projectName}',
      type: 'income',
      tags: ['Freelance', project.clientName],
    );

    expenseNotifier.addItem(transaction);
  }

  void logDebtPayment(DebtItem debt, double amount) {
    final expenseNotifier = _ref.read(expenseListProvider.notifier);

    final transaction = ExpenseItem(
      id: 'debt_payment_${debt.id}_${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      category: 'Debt',
      amount: amount,
      isPaid: true,
      notes: 'Debt Repayment: ${debt.creditor}',
      type: 'expense',
      tags: ['Debt', debt.creditor],
    );

    expenseNotifier.addItem(transaction);
  }

  void logGoalDeposit(GoalItem goal, double amount) {
    final expenseNotifier = _ref.read(expenseListProvider.notifier);

    final transaction = ExpenseItem(
      id: 'goal_deposit_${goal.id}_${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      category: 'Savings', // Ensure 'Savings' exists or is handled
      amount: amount,
      isPaid: true,
      notes: 'Goal Deposit: ${goal.goalName}',
      type: 'expense',
      tags: ['Goal', 'Savings', goal.goalName],
    );

    expenseNotifier.addItem(transaction);
  }
}
