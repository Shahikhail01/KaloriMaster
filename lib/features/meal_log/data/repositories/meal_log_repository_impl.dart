import 'package:dartz/dartz.dart';
import 'package:hive_ce/hive.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/meal_log.dart';
import '../../domain/repositories/meal_log_repository.dart';
import '../models/meal_log_hive_model.dart';

/// Local datasource for meal logs (Hive-based)
abstract class MealLogLocalDataSource {
  Future<MealLogHiveModel?> getMealLogForDate(DateTime date);
  Future<List<MealLogHiveModel>> getMealLogsForDateRange(
      DateTime startDate, DateTime endDate);
  Future<void> saveMealLog(MealLogHiveModel model);
  Future<void> deleteMealLog(DateTime date);
}

class MealLogLocalDataSourceImpl implements MealLogLocalDataSource {
  static const String boxName = 'meal_logs';

  final HiveInterface hive;

  MealLogLocalDataSourceImpl(this.hive);

  /// Generate key for a date (format: yyyy-MM-dd for easy sorting)
  String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<MealLogHiveModel?> getMealLogForDate(DateTime date) async {
    try {
      final box = await hive.openBox<MealLogHiveModel>(boxName);
      return box.get(_dateKey(date));
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<MealLogHiveModel>> getMealLogsForDateRange(
      DateTime startDate, DateTime endDate) async {
    try {
      final box = await hive.openBox<MealLogHiveModel>(boxName);
      final logs = <MealLogHiveModel>[];

      DateTime current =
          DateTime(startDate.year, startDate.month, startDate.day);
      final end = DateTime(endDate.year, endDate.month, endDate.day);

      while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
        final log = box.get(_dateKey(current));
        if (log != null) {
          logs.add(log);
        }
        current = current.add(const Duration(days: 1));
      }

      return logs;
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> saveMealLog(MealLogHiveModel model) async {
    try {
      final box = await hive.openBox<MealLogHiveModel>(boxName);
      await box.put(_dateKey(model.date), model);
    } catch (e) {
      throw Exception('Failed to save meal log: $e');
    }
  }

  @override
  Future<void> deleteMealLog(DateTime date) async {
    try {
      final box = await hive.openBox<MealLogHiveModel>(boxName);
      await box.delete(_dateKey(date));
    } catch (e) {
      throw Exception('Failed to delete meal log: $e');
    }
  }
}

/// Repository implementation for MealLogRepository
class MealLogRepositoryImpl implements MealLogRepository {
  final MealLogLocalDataSource localDataSource;

  MealLogRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, MealLog?>> getMealLogForDate(DateTime date) async {
    try {
      final model = await localDataSource.getMealLogForDate(date);
      return Right(model?.toDomain());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MealLog>>> getMealLogsForDateRange(
      DateTime startDate, DateTime endDate) async {
    try {
      final models =
          await localDataSource.getMealLogsForDateRange(startDate, endDate);
      return Right(models.map((m) => m.toDomain()).toList());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveMealLog(MealLog mealLog) async {
    try {
      final model = MealLogHiveModel.fromDomain(mealLog);
      await localDataSource.saveMealLog(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addMealEntry(
      String mealCategory, MealEntry entry) async {
    try {
      final now = DateTime.now();
      final dateKey = DateTime(now.year, now.month, now.day);

      final existing = await getMealLogForDate(dateKey);
      final existingLog = existing.fold<MealLog?>(
        (_) => null,
        (log) => log,
      );

      late MealLog updated;
      if (existingLog != null) {
        updated = existingLog.addMealEntry(mealCategory, entry);
      } else {
        updated = MealLog(
          id: '${dateKey.toIso8601String()}_${entry.id}',
          date: dateKey,
          meals: {
            mealCategory:
                MealLogCategory(category: mealCategory, entries: [entry])
          },
          createdAt: now,
          updatedAt: now,
        );
      }

      return saveMealLog(updated);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeMealEntry(
      DateTime date, String mealCategory, String entryId) async {
    try {
      final existing = await getMealLogForDate(date);

      final log = existing.fold<MealLog?>(
        (_) => null,
        (value) => value,
      );

      if (log != null) {
        final updated = log.removeMealEntry(mealCategory, entryId);
        return saveMealLog(updated);
      }

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateMealEntry(DateTime date,
      String mealCategory, String entryId, MealEntry updatedEntry) async {
    try {
      final existing = await getMealLogForDate(date);

      final log = existing.fold<MealLog?>(
        (_) => null,
        (value) => value,
      );

      if (log != null) {
        final updated =
            log.updateMealEntry(mealCategory, entryId, updatedEntry);
        return saveMealLog(updated);
      }

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMealLog(DateTime date) async {
    try {
      await localDataSource.deleteMealLog(date);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, MealLog?>> getTodaysMealLog() {
    return getMealLogForDate(DateTime.now());
  }
}
