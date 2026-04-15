import 'package:hive_ce/hive.dart';
import '../models/saved_meal_hive_model.dart';
import '../models/saved_restaurant_hive_model.dart';

abstract class DiscoveryLocalDataSource {
  Future<void> saveMeal(SavedMealHiveModel meal);
  Future<List<SavedMealHiveModel>> getSavedMeals();
  Future<void> deleteMeal(String mealId);

  Future<void> saveRestaurant(SavedRestaurantHiveModel restaurant);
  Future<List<SavedRestaurantHiveModel>> getSavedRestaurants();
  Future<void> deleteRestaurant(String restaurantId);
}

class DiscoveryLocalDataSourceImpl implements DiscoveryLocalDataSource {
  static const String _mealsBoxName = 'saved_meals_box';
  static const String _restaurantsBoxName = 'saved_restaurants_box';

  @override
  Future<void> saveMeal(SavedMealHiveModel meal) async {
    final box = await Hive.openBox<SavedMealHiveModel>(_mealsBoxName);
    await box.put(meal.id, meal);
  }

  @override
  Future<List<SavedMealHiveModel>> getSavedMeals() async {
    final box = await Hive.openBox<SavedMealHiveModel>(_mealsBoxName);
    return box.values.toList();
  }

  @override
  Future<void> deleteMeal(String mealId) async {
    final box = await Hive.openBox<SavedMealHiveModel>(_mealsBoxName);
    await box.delete(mealId);
  }

  @override
  Future<void> saveRestaurant(SavedRestaurantHiveModel restaurant) async {
    final box = await Hive.openBox<SavedRestaurantHiveModel>(_restaurantsBoxName);
    await box.put(restaurant.id, restaurant);
  }

  @override
  Future<List<SavedRestaurantHiveModel>> getSavedRestaurants() async {
    final box = await Hive.openBox<SavedRestaurantHiveModel>(_restaurantsBoxName);
    return box.values.toList();
  }

  @override
  Future<void> deleteRestaurant(String restaurantId) async {
    final box = await Hive.openBox<SavedRestaurantHiveModel>(_restaurantsBoxName);
    await box.delete(restaurantId);
  }
}
