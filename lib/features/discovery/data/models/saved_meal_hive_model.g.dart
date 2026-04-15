// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_meal_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SavedMealHiveModelAdapter extends TypeAdapter<SavedMealHiveModel> {
  @override
  final int typeId = 6;

  @override
  SavedMealHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavedMealHiveModel()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..nutritionInfoJson = (fields[2] as Map).cast<String, dynamic>()
      ..savedAt = fields[3] as DateTime
      ..restaurantName = fields[4] as String?
      ..note = fields[5] as String?
      ..rating = fields[6] as double?;
  }

  @override
  void write(BinaryWriter writer, SavedMealHiveModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.nutritionInfoJson)
      ..writeByte(3)
      ..write(obj.savedAt)
      ..writeByte(4)
      ..write(obj.restaurantName)
      ..writeByte(5)
      ..write(obj.note)
      ..writeByte(6)
      ..write(obj.rating);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedMealHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
