import 'package:hive/hive.dart';

part 'investment_asset.g.dart';

@HiveType(typeId: 2)
class InvestmentAsset extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String type; // Crypto, Stocks, Gold, etc.

  @HiveField(3)
  String platform;

  @HiveField(4)
  DateTime purchaseDate;

  @HiveField(5)
  double unitPriceAtPurchase;

  @HiveField(6)
  double quantity;

  @HiveField(7)
  double currentPrice;

  @HiveField(8)
  String currency;

  @HiveField(9)
  double exchangeRate;

  InvestmentAsset({
    required this.id,
    required this.name,
    required this.type,
    required this.platform,
    required this.purchaseDate,
    required this.unitPriceAtPurchase,
    required this.quantity,
    required this.currentPrice,
    this.currency = 'USD', // Default to USD for investments often
    this.exchangeRate = 1.0,
  });

  double get totalPaid => quantity * unitPriceAtPurchase * exchangeRate;
  double get currentValue => quantity * currentPrice * exchangeRate;
  double get profitLoss => currentValue - totalPaid;
}
