// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DebtItemAdapter extends TypeAdapter<DebtItem> {
  @override
  final int typeId = 4;

  @override
  DebtItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DebtItem(
      id: fields[0] as String,
      creditor: fields[1] as String,
      reason: fields[2] as String,
      originalAmount: fields[3] as double,
      amountPaid: fields[4] as double,
      dueDate: fields[5] as DateTime,
      status: fields[6] as String,
      currency: fields[9] as String? ?? 'EGP',
      interestRate: (fields[8] as double?) ?? 0.0,
    );
  }

  @override
  void write(BinaryWriter writer, DebtItem obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.creditor)
      ..writeByte(2)
      ..write(obj.reason)
      ..writeByte(3)
      ..write(obj.originalAmount)
      ..writeByte(4)
      ..write(obj.amountPaid)
      ..writeByte(5)
      ..write(obj.dueDate)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.interestRate)
      ..writeByte(9)
      ..write(obj.currency);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DebtItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
