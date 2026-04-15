import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/saved_meal.dart';
import '../entities/saved_restaurant.dart';

abstract class DiscoveryRepository {
  Future<Either<Failure, void>> saveMeal(SavedMeal meal);
  Future<Either<Failure, List<SavedMeal>>> getSavedMeals();
  Future<Either<Failure, void>> deleteMeal(String mealId);

  Future<Either<Failure, void>> saveRestaurant(SavedRestaurant restaurant);
  Future<Either<Failure, List<SavedRestaurant>>> getSavedRestaurants();
  Future<Either<Failure, void>> deleteRestaurant(String restaurantId);
}
