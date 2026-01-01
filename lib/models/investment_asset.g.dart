// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'investment_asset.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class InvestmentAssetAdapter extends TypeAdapter<InvestmentAsset> {
  @override
  final int typeId = 2;

  @override
  InvestmentAsset read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return InvestmentAsset(
      id: fields[0] as String,
      name: fields[1] as String,
      type: fields[2] as String,
      platform: fields[3] as String,
      purchaseDate: fields[4] as DateTime,
      unitPriceAtPurchase: fields[5] as double,
      quantity: fields[6] as double,
      currentPrice: fields[7] as double,
      currency: fields[8] as String,
      exchangeRate: fields[9] as double,
    );
  }

  @override
  void write(BinaryWriter writer, InvestmentAsset obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.platform)
      ..writeByte(4)
      ..write(obj.purchaseDate)
      ..writeByte(5)
      ..write(obj.unitPriceAtPurchase)
      ..writeByte(6)
      ..write(obj.quantity)
      ..writeByte(7)
      ..write(obj.currentPrice)
      ..writeByte(8)
      ..write(obj.currency)
      ..writeByte(9)
      ..write(obj.exchangeRate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvestmentAssetAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
