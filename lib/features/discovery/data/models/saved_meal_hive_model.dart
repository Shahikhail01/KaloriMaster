import 'package:hive_ce/hive.dart';
import '../../../calorie_lookup/data/models/nutrition_info_model.dart';
import '../../domain/entities/saved_meal.dart';

part 'saved_meal_hive_model.g.dart';

@HiveType(typeId: 6)
class SavedMealHiveModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late Map<String, dynamic> nutritionInfoJson;

  @HiveField(3)
  late DateTime savedAt;

  @HiveField(4)
  String? restaurantName;

  @HiveField(5)
  String? note;

  @HiveField(6)
  double? rating;

  SavedMealHiveModel();

  SavedMeal toDomain() {
    return SavedMeal(
      id: id,
      name: name,
      nutritionInfo: NutritionInfoModel.fromJson(nutritionInfoJson),
      savedAt: savedAt,
      restaurantName: restaurantName,
      note: note,
      rating: rating,
    );
  }

  static SavedMealHiveModel fromDomain(SavedMeal entity) {
    return SavedMealHiveModel()
      ..id = entity.id
      ..name = entity.name
      ..nutritionInfoJson = (entity.nutritionInfo as NutritionInfoModel).toJson()
      ..savedAt = entity.savedAt
      ..restaurantName = entity.restaurantName
      ..note = entity.note
      ..rating = entity.rating;
  }
}
