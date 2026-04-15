import 'package:hive_ce/hive.dart';
import '../../domain/entities/saved_restaurant.dart';

part 'saved_restaurant_hive_model.g.dart';

@HiveType(typeId: 7)
class SavedRestaurantHiveModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String address;

  @HiveField(3)
  String? cuisine;

  @HiveField(4)
  late DateTime savedAt;

  @HiveField(5)
  String? healthVerdict;

  @HiveField(6)
  String? averageGrade;

  @HiveField(7)
  List<String> availableTags = const [];

  SavedRestaurantHiveModel();

  SavedRestaurant toDomain() {
    return SavedRestaurant(
      id: id,
      name: name,
      address: address,
      cuisine: cuisine,
      savedAt: savedAt,
      healthVerdict: healthVerdict,
      averageGrade: averageGrade,
      availableTags: availableTags,
    );
  }

  static SavedRestaurantHiveModel fromDomain(SavedRestaurant entity) {
    return SavedRestaurantHiveModel()
      ..id = entity.id
      ..name = entity.name
      ..address = entity.address
      ..cuisine = entity.cuisine
      ..savedAt = entity.savedAt
      ..healthVerdict = entity.healthVerdict
      ..averageGrade = entity.averageGrade
      ..availableTags = entity.availableTags;
  }
}
