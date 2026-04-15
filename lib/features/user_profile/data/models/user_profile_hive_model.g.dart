// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserProfileHiveModelAdapter extends TypeAdapter<UserProfileHiveModel> {
  @override
  final int typeId = 1;

  @override
  UserProfileHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfileHiveModel(
      id: fields[0] as String?,
      heightCm: fields[1] as double?,
      weightKg: fields[2] as double?,
      ageYears: fields[3] as int?,
      gender: fields[4] as String?,
      activityLevelIndex: fields[5] as int?,
      goalIndex: fields[6] as int?,
      healthFocusIndex: fields[7] as int?,
      createdAt: fields[8] as DateTime?,
      updatedAt: fields[9] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfileHiveModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.heightCm)
      ..writeByte(2)
      ..write(obj.weightKg)
      ..writeByte(3)
      ..write(obj.ageYears)
      ..writeByte(4)
      ..write(obj.gender)
      ..writeByte(5)
      ..write(obj.activityLevelIndex)
      ..writeByte(6)
      ..write(obj.goalIndex)
      ..writeByte(7)
      ..write(obj.healthFocusIndex)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
