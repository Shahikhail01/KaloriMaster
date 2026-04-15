import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/saved_meal.dart';
import '../entities/saved_restaurant.dart';
import '../repositories/discovery_repository.dart';

class GetSavedMealsUseCase implements UseCase<List<SavedMeal>, NoParams> {
  final DiscoveryRepository repository;
  GetSavedMealsUseCase(this.repository);

  @override
  Future<Either<Failure, List<SavedMeal>>> call(NoParams params) async {
    return repository.getSavedMeals();
  }
}

class SaveMealUseCase implements UseCase<void, SavedMeal> {
  final DiscoveryRepository repository;
  SaveMealUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(SavedMeal meal) async {
    return repository.saveMeal(meal);
  }
}

class GetSavedRestaurantsUseCase implements UseCase<List<SavedRestaurant>, NoParams> {
  final DiscoveryRepository repository;
  GetSavedRestaurantsUseCase(this.repository);

  @override
  Future<Either<Failure, List<SavedRestaurant>>> call(NoParams params) async {
    return repository.getSavedRestaurants();
  }
}

class SaveRestaurantUseCase implements UseCase<void, SavedRestaurant> {
  final DiscoveryRepository repository;
  SaveRestaurantUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(SavedRestaurant restaurant) async {
    return repository.saveRestaurant(restaurant);
  }
}

class DeleteMealUseCase implements UseCase<void, String> {
  final DiscoveryRepository repository;
  DeleteMealUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String mealId) async {
    return repository.deleteMeal(mealId);
  }
}

class DeleteRestaurantUseCase implements UseCase<void, String> {
  final DiscoveryRepository repository;
  DeleteRestaurantUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String restaurantId) async {
    return repository.deleteRestaurant(restaurantId);
  }
}
