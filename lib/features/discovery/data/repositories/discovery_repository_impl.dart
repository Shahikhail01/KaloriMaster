import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/saved_meal.dart';
import '../../domain/entities/saved_restaurant.dart';
import '../../domain/repositories/discovery_repository.dart';
import '../datasources/discovery_local_datasource.dart';
import '../models/saved_meal_hive_model.dart';
import '../models/saved_restaurant_hive_model.dart';

class DiscoveryRepositoryImpl implements DiscoveryRepository {
  final DiscoveryLocalDataSource localDataSource;

  DiscoveryRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, void>> saveMeal(SavedMeal meal) async {
    try {
      final model = SavedMealHiveModel.fromDomain(meal);
      await localDataSource.saveMeal(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<SavedMeal>>> getSavedMeals() async {
    try {
      final models = await localDataSource.getSavedMeals();
      final domains = models.map((m) => m.toDomain()).toList();
      return Right(domains);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMeal(String mealId) async {
    try {
      await localDataSource.deleteMeal(mealId);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveRestaurant(SavedRestaurant restaurant) async {
    try {
      final model = SavedRestaurantHiveModel.fromDomain(restaurant);
      await localDataSource.saveRestaurant(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<SavedRestaurant>>> getSavedRestaurants() async {
    try {
      final models = await localDataSource.getSavedRestaurants();
      final domains = models.map((m) => m.toDomain()).toList();
      return Right(domains);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRestaurant(String restaurantId) async {
    try {
      await localDataSource.deleteRestaurant(restaurantId);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
