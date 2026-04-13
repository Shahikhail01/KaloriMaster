import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/network_info.dart';
import '../../domain/entities/nutrition_info.dart';
import '../../domain/repositories/nutrition_repository.dart';
import '../datasources/nutrition_local_datasource.dart';
import '../datasources/nutrition_remote_datasource.dart';
class NutritionRepositoryImpl implements NutritionRepository {
  final NutritionRemoteDataSource _remote;
  final NutritionLocalDataSource _local;
  final NetworkInfo _networkInfo;

  NutritionRepositoryImpl(this._remote, this._local, this._networkInfo);

  @override
  Future<Either<Failure, NutritionInfo>> getNutritionInfo(
      String foodName) async {
    final cached = await _local.getCachedNutrition(foodName);
    if (cached != null) return Right(cached);

    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final info = await _remote.getNutritionInfo(foodName);
      await _local.cacheNutrition(info);
      return Right(info);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<NutritionInfo>>> getNutritionBatch(
      List<String> foodNames) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final infos = await _remote.getNutritionBatch(foodNames);
      for (final info in infos) {
        await _local.cacheNutrition(info);
      }
      return Right(infos);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, NutritionInfo?>> getCachedNutrition(
      String foodName) async {
    try {
      final cached = await _local.getCachedNutrition(foodName);
      return Right(cached);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
