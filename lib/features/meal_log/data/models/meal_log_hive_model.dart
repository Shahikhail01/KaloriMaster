import 'package:hive_ce/hive.dart';
import '../../domain/entities/meal_log.dart';

part 'meal_log_hive_model.g.dart';

@HiveType(typeId: 2)
class MealEntryHiveModel {
  @HiveField(0)
  String id;

  @HiveField(1)
  String foodName;

  @HiveField(2)
  double calories;

  @HiveField(3)
  double? protein;

  @HiveField(4)
  double? carbs;

  @HiveField(5)
  double? fat;

  @HiveField(6)
  double portionMultiplier;

  @HiveField(7)
  DateTime addedAt;

  @HiveField(8)
  String? restaurantName;

  @HiveField(9)
  String? healthGrade;

  MealEntryHiveModel({
    required this.id,
    required this.foodName,
    required this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.portionMultiplier = 1.0,
    required this.addedAt,
    this.restaurantName,
    this.healthGrade,
  });

  MealEntry toDomain() {
    return MealEntry(
      id: id,
      foodName: foodName,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      portionMultiplier: portionMultiplier,
      addedAt: addedAt,
      restaurantName: restaurantName,
      healthGrade: healthGrade,
    );
  }

  static MealEntryHiveModel fromDomain(MealEntry entity) {
    return MealEntryHiveModel(
      id: entity.id,
      foodName: entity.foodName,
      calories: entity.calories,
      protein: entity.protein,
      carbs: entity.carbs,
      fat: entity.fat,
      portionMultiplier: entity.portionMultiplier,
      addedAt: entity.addedAt,
      restaurantName: entity.restaurantName,
      healthGrade: entity.healthGrade,
    );
  }
}

@HiveType(typeId: 3)
class MealLogCategoryHiveModel {
  @HiveField(0)
  String category;

  @HiveField(1)
  List<MealEntryHiveModel> entries;

  MealLogCategoryHiveModel({
    required this.category,
    required this.entries,
  });

  MealLogCategory toDomain() {
    return MealLogCategory(
      category: category,
      entries: entries.map((e) => e.toDomain()).toList(),
    );
  }

  static MealLogCategoryHiveModel fromDomain(MealLogCategory entity) {
    return MealLogCategoryHiveModel(
      category: entity.category,
      entries:
          entity.entries.map((e) => MealEntryHiveModel.fromDomain(e)).toList(),
    );
  }
}

@HiveType(typeId: 4)
class MealLogHiveModel {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  Map<String, MealLogCategoryHiveModel> meals;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime updatedAt;

  MealLogHiveModel({
    required this.id,
    required this.date,
    required this.meals,
    required this.createdAt,
    required this.updatedAt,
  });

  MealLog toDomain() {
    return MealLog(
      id: id,
      date: date,
      meals: meals.map((key, value) => MapEntry(key, value.toDomain())),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static MealLogHiveModel fromDomain(MealLog entity) {
    return MealLogHiveModel(
      id: entity.id,
      date: entity.date,
      meals: entity.meals.map((key, value) =>
          MapEntry(key, MealLogCategoryHiveModel.fromDomain(value))),
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
