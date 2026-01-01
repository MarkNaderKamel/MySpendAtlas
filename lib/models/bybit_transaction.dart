import 'package:hive/hive.dart';

part 'bybit_transaction.g.dart';

@HiveType(typeId: 13) // Unique typeId (10 is used by SubscriptionItem)
class BybitTransaction extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String description;

  @HiveField(4)
  String paidBy; // 'me' or friend's name

  @HiveField(5)
  String currency;

  @HiveField(6)
  bool isReimbursed; // If paidBy is 'me', has the friend reimbursed?

  @HiveField(7)
  String? friendName; // Name of friend using the card (if paidBy is friend)

  @HiveField(8)
  String? notes;

  @HiveField(9)
  String? screenshotPath; // Path to payment proof screenshot

  BybitTransaction({
    required this.id,
    required this.date,
    required this.amount,
    required this.description,
    required this.paidBy,
    this.currency = 'USD',
    this.isReimbursed = false,
    this.friendName,
    this.notes,
    this.screenshotPath,
  });

  /// Returns true if this transaction should be deducted from user's income/expenses
  bool get affectsMyBalance => paidBy == 'me' && !isReimbursed;

  /// Returns the display name for who paid
  String get paidByDisplay {
    if (paidBy == 'me') return 'Me';
    return friendName ?? paidBy;
  }
}
