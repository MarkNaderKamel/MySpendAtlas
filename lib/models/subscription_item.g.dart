// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SubscriptionItemAdapter extends TypeAdapter<SubscriptionItem> {
  @override
  final int typeId = 10;

  @override
  SubscriptionItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SubscriptionItem(
      id: fields[0] as String,
      name: fields[1] as String,
      amount: fields[2] as double,
      currency: fields[3] as String,
      cycle: fields[4] as String,
      startDate: fields[5] as DateTime,
      nextDueDate: fields[6] as DateTime?,
      category: fields[7] as String,
      isActive: fields[8] as bool,
      notes: fields[9] as String?,
      iconName: fields[10] as String?,
      colorValue: fields[11] as int?,
      reminderEnabled: fields[12] as bool,
      reminderDaysBefore: fields[13] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SubscriptionItem obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.currency)
      ..writeByte(4)
      ..write(obj.cycle)
      ..writeByte(5)
      ..write(obj.startDate)
      ..writeByte(6)
      ..write(obj.nextDueDate)
      ..writeByte(7)
      ..write(obj.category)
      ..writeByte(8)
      ..write(obj.isActive)
      ..writeByte(9)
      ..write(obj.notes)
      ..writeByte(10)
      ..write(obj.iconName)
      ..writeByte(11)
      ..write(obj.colorValue)
      ..writeByte(12)
      ..write(obj.reminderEnabled)
      ..writeByte(13)
      ..write(obj.reminderDaysBefore);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubscriptionItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
