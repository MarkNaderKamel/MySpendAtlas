// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bybit_transaction.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BybitTransactionAdapter extends TypeAdapter<BybitTransaction> {
  @override
  final int typeId = 13;

  @override
  BybitTransaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BybitTransaction(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      amount: fields[2] as double,
      description: fields[3] as String,
      paidBy: fields[4] as String,
      currency: fields[5] as String,
      isReimbursed: fields[6] as bool,
      friendName: fields[7] as String?,
      notes: fields[8] as String?,
      screenshotPath: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, BybitTransaction obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.paidBy)
      ..writeByte(5)
      ..write(obj.currency)
      ..writeByte(6)
      ..write(obj.isReimbursed)
      ..writeByte(7)
      ..write(obj.friendName)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.screenshotPath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BybitTransactionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
