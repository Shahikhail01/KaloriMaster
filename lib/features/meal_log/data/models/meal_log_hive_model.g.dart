// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_log_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MealEntryHiveModelAdapter extends TypeAdapter<MealEntryHiveModel> {
  @override
  final int typeId = 2;

  @override
  MealEntryHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MealEntryHiveModel(
      id: fields[0] as String,
      foodName: fields[1] as String,
      calories: fields[2] as double,
      protein: fields[3] as double?,
      carbs: fields[4] as double?,
      fat: fields[5] as double?,
      portionMultiplier: fields[6] as double,
      addedAt: fields[7] as DateTime,
      restaurantName: fields[8] as String?,
      healthGrade: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, MealEntryHiveModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.foodName)
      ..writeByte(2)
      ..write(obj.calories)
      ..writeByte(3)
      ..write(obj.protein)
      ..writeByte(4)
      ..write(obj.carbs)
      ..writeByte(5)
      ..write(obj.fat)
      ..writeByte(6)
      ..write(obj.portionMultiplier)
      ..writeByte(7)
      ..write(obj.addedAt)
      ..writeByte(8)
      ..write(obj.restaurantName)
      ..writeByte(9)
      ..write(obj.healthGrade);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealEntryHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MealLogCategoryHiveModelAdapter
    extends TypeAdapter<MealLogCategoryHiveModel> {
  @override
  final int typeId = 3;

  @override
  MealLogCategoryHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MealLogCategoryHiveModel(
      category: fields[0] as String,
      entries: (fields[1] as List).cast<MealEntryHiveModel>(),
    );
  }

  @override
  void write(BinaryWriter writer, MealLogCategoryHiveModel obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.category)
      ..writeByte(1)
      ..write(obj.entries);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealLogCategoryHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MealLogHiveModelAdapter extends TypeAdapter<MealLogHiveModel> {
  @override
  final int typeId = 4;

  @override
  MealLogHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MealLogHiveModel(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      meals: (fields[2] as Map).cast<String, MealLogCategoryHiveModel>(),
      createdAt: fields[3] as DateTime,
      updatedAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, MealLogHiveModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.meals)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealLogHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
