// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'net_worth_snapshot.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NetWorthSnapshotAdapter extends TypeAdapter<NetWorthSnapshot> {
  @override
  final int typeId = 7;

  @override
  NetWorthSnapshot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NetWorthSnapshot(
      date: fields[0] as DateTime,
      netWorth: fields[1] as double,
      totalAssets: fields[2] as double,
      totalLiabilities: fields[3] as double,
    );
  }

  @override
  void write(BinaryWriter writer, NetWorthSnapshot obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.netWorth)
      ..writeByte(2)
      ..write(obj.totalAssets)
      ..writeByte(3)
      ..write(obj.totalLiabilities);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NetWorthSnapshotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
