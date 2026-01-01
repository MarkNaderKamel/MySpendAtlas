// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'achievement_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AchievementItemAdapter extends TypeAdapter<AchievementItem> {
  @override
  final int typeId = 11;

  @override
  AchievementItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AchievementItem(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      iconName: fields[3] as String,
      colorValue: fields[4] as int,
      isUnlocked: fields[5] as bool,
      unlockedAt: fields[6] as DateTime?,
      category: fields[7] as String,
      points: fields[8] as int,
      progressValue: fields[9] as double?,
      targetValue: fields[10] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, AchievementItem obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.iconName)
      ..writeByte(4)
      ..write(obj.colorValue)
      ..writeByte(5)
      ..write(obj.isUnlocked)
      ..writeByte(6)
      ..write(obj.unlockedAt)
      ..writeByte(7)
      ..write(obj.category)
      ..writeByte(8)
      ..write(obj.points)
      ..writeByte(9)
      ..write(obj.progressValue)
      ..writeByte(10)
      ..write(obj.targetValue);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AchievementItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class UserStatsAdapter extends TypeAdapter<UserStats> {
  @override
  final int typeId = 12;

  @override
  UserStats read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserStats(
      currentStreak: fields[0] as int,
      longestStreak: fields[1] as int,
      lastActiveDate: fields[2] as DateTime?,
      totalPoints: fields[3] as int,
      goalsCompleted: fields[4] as int,
      budgetsCreated: fields[5] as int,
      totalSaved: fields[6] as double,
      transactionsLogged: fields[7] as int,
      level: fields[8] as String,
    );
  }

  @override
  void write(BinaryWriter writer, UserStats obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.currentStreak)
      ..writeByte(1)
      ..write(obj.longestStreak)
      ..writeByte(2)
      ..write(obj.lastActiveDate)
      ..writeByte(3)
      ..write(obj.totalPoints)
      ..writeByte(4)
      ..write(obj.goalsCompleted)
      ..writeByte(5)
      ..write(obj.budgetsCreated)
      ..writeByte(6)
      ..write(obj.totalSaved)
      ..writeByte(7)
      ..write(obj.transactionsLogged)
      ..writeByte(8)
      ..write(obj.level);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserStatsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
