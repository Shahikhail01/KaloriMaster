import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/network_info.dart';
import '../../../user_profile/domain/repositories/user_profile_repository.dart';
import '../../domain/entities/nutrition_info.dart';
import '../../domain/repositories/nutrition_repository.dart';
import '../../../discovery/domain/services/health_grading_service.dart';
import '../datasources/nutrition_local_datasource.dart';
import '../datasources/nutrition_remote_datasource.dart';
import '../models/nutrition_info_model.dart';

class NutritionRepositoryImpl implements NutritionRepository {
  final NutritionRemoteDataSource _remote;
  final NutritionLocalDataSource _local;
  final NetworkInfo _networkInfo;
  final UserProfileRepository _userProfileRepository;
  final HealthGradingService _healthGradingService;

  NutritionRepositoryImpl(
    this._remote,
    this._local,
    this._networkInfo,
    this._userProfileRepository,
    this._healthGradingService,
  );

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

      // Apply health grading and verdict
      final profileResult = await _userProfileRepository.getUserProfile();
      final profile = profileResult.fold((_) => null, (p) => p);

      final grade = _healthGradingService.calculateGrade(info, profile);
      final verdict = _healthGradingService.generateVerdict(info, grade);

      final enhancedInfo = info.copyWith(
        healthGrade: grade,
        aiVerdict: verdict,
      );

      await _local.cacheNutrition(NutritionInfoModel.fromDomain(enhancedInfo));
      return Right(enhancedInfo);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<NutritionInfo>>> getNutritionBatch(
      List<String> foodNames) async {
    final List<NutritionInfo> results = [];
    final List<String> missingNames = [];

    // 1. Check cache for each item
    for (final name in foodNames) {
      final cached = await _local.getCachedNutrition(name);
      if (cached != null) {
        results.add(cached);
      } else {
        missingNames.add(name);
      }
    }

    // 2. If everything is cached, return immediately
    if (missingNames.isEmpty) {
      return Right(results);
    }

    // 3. Check connectivity for missing items
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      // 4. Fetch only missing items from Remote AI
      final remoteInfos = await _remote.getNutritionBatch(missingNames);

      // Apply health grading and verdict
      final profileResult = await _userProfileRepository.getUserProfile();
      final profile = profileResult.fold((_) => null, (p) => p);

      // 5. Cache new results and add to final list
      for (final info in remoteInfos) {
        final grade = _healthGradingService.calculateGrade(info, profile);
        final verdict = _healthGradingService.generateVerdict(info, grade);

        final enhancedInfo = info.copyWith(
          healthGrade: grade,
          aiVerdict: verdict,
        );

        await _local.cacheNutrition(NutritionInfoModel.fromDomain(enhancedInfo));
        results.add(enhancedInfo);
      }

      return Right(results);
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
