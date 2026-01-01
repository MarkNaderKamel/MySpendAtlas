// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'net_worth_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NetWorthEntryAdapter extends TypeAdapter<NetWorthEntry> {
  @override
  final int typeId = 7;

  @override
  NetWorthEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NetWorthEntry(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      totalAssets: fields[2] as double,
      totalLiabilities: fields[3] as double,
      investmentValue: fields[4] as double,
      savingsValue: fields[5] as double,
      debtValue: fields[6] as double,
    );
  }

  @override
  void write(BinaryWriter writer, NetWorthEntry obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.totalAssets)
      ..writeByte(3)
      ..write(obj.totalLiabilities)
      ..writeByte(4)
      ..write(obj.investmentValue)
      ..writeByte(5)
      ..write(obj.savingsValue)
      ..writeByte(6)
      ..write(obj.debtValue);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NetWorthEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
