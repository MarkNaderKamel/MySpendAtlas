import 'package:hive/hive.dart';

part 'net_worth_snapshot.g.dart';

@HiveType(typeId: 7)
class NetWorthSnapshot extends HiveObject {
  @HiveField(0)
  DateTime date;

  @HiveField(1)
  double netWorth;

  @HiveField(2)
  double totalAssets;

  @HiveField(3)
  double totalLiabilities;

  NetWorthSnapshot({
    required this.date,
    required this.netWorth,
    required this.totalAssets,
    required this.totalLiabilities,
  });
}
