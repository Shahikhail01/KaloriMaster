import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/nutrition_info.dart';

abstract class NutritionRepository {
  Future<Either<Failure, NutritionInfo>> getNutritionInfo(String foodName);
  Future<Either<Failure, List<NutritionInfo>>> getNutritionBatch(
      List<String> foodNames);
  Future<Either<Failure, NutritionInfo?>> getCachedNutrition(String foodName);
}
