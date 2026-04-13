import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/nutrition_info.dart';
import '../repositories/nutrition_repository.dart';

class GetNutritionInfoUseCase
    implements UseCase<NutritionInfo, GetNutritionParams> {
  final NutritionRepository _repository;

  GetNutritionInfoUseCase(this._repository);

  @override
  Future<Either<Failure, NutritionInfo>> call(GetNutritionParams params) {
    return _repository.getNutritionInfo(params.foodName);
  }
}

class GetNutritionParams {
  final String foodName;
  GetNutritionParams(this.foodName);
}

class GetNutritionBatchUseCase
    implements UseCase<List<NutritionInfo>, GetNutritionBatchParams> {
  final NutritionRepository _repository;

  GetNutritionBatchUseCase(this._repository);

  @override
  Future<Either<Failure, List<NutritionInfo>>> call(
      GetNutritionBatchParams params) {
    return _repository.getNutritionBatch(params.foodNames);
  }
}

class GetNutritionBatchParams {
  final List<String> foodNames;
  GetNutritionBatchParams(this.foodNames);
}
