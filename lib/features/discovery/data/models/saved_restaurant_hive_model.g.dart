// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_restaurant_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SavedRestaurantHiveModelAdapter
    extends TypeAdapter<SavedRestaurantHiveModel> {
  @override
  final int typeId = 7;

  @override
  SavedRestaurantHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavedRestaurantHiveModel()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..address = fields[2] as String
      ..cuisine = fields[3] as String?
      ..savedAt = fields[4] as DateTime
      ..healthVerdict = fields[5] as String?
      ..averageGrade = fields[6] as String?
      ..availableTags = (fields[7] as List).cast<String>();
  }

  @override
  void write(BinaryWriter writer, SavedRestaurantHiveModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.address)
      ..writeByte(3)
      ..write(obj.cuisine)
      ..writeByte(4)
      ..write(obj.savedAt)
      ..writeByte(5)
      ..write(obj.healthVerdict)
      ..writeByte(6)
      ..write(obj.averageGrade)
      ..writeByte(7)
      ..write(obj.availableTags);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedRestaurantHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
