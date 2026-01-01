// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'freelance_project.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FreelanceProjectAdapter extends TypeAdapter<FreelanceProject> {
  @override
  final int typeId = 3;

  @override
  FreelanceProject read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FreelanceProject(
      id: fields[0] as String,
      projectName: fields[1] as String,
      clientName: fields[2] as String,
      startDate: fields[3] as DateTime,
      deliveryDate: fields[4] as DateTime,
      agreedAmount: fields[5] as double,
      advancePayment: fields[6] as double,
      paymentStatus: fields[7] as String,
      notes: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, FreelanceProject obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.projectName)
      ..writeByte(2)
      ..write(obj.clientName)
      ..writeByte(3)
      ..write(obj.startDate)
      ..writeByte(4)
      ..write(obj.deliveryDate)
      ..writeByte(5)
      ..write(obj.agreedAmount)
      ..writeByte(6)
      ..write(obj.advancePayment)
      ..writeByte(7)
      ..write(obj.paymentStatus)
      ..writeByte(8)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FreelanceProjectAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
