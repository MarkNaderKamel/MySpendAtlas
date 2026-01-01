import 'package:hive/hive.dart';

part 'net_worth_entry.g.dart';

@HiveType(typeId: 7)
class NetWorthEntry extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  double totalAssets;

  @HiveField(3)
  double totalLiabilities;

  @HiveField(4)
  double investmentValue;

  @HiveField(5)
  double savingsValue;

  @HiveField(6)
  double debtValue;

  NetWorthEntry({
    required this.id,
    required this.date,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.investmentValue,
    required this.savingsValue,
    required this.debtValue,
  });

  double get netWorth => totalAssets - totalLiabilities;
}
