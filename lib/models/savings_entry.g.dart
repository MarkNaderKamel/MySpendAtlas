// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'savings_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SavingsEntryAdapter extends TypeAdapter<SavingsEntry> {
  @override
  final int typeId = 5;

  @override
  SavingsEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavingsEntry(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      amount: fields[2] as double,
      type: fields[3] as String,
      goal: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SavingsEntry obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.goal);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavingsEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
