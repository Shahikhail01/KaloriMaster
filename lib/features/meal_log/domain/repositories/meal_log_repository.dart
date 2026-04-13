import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/meal_log.dart';

/// Repository interface for meal logging
/// Handles storing, retrieving, and updating daily meal logs
abstract class MealLogRepository {
  /// Get meal log for a specific date
  Future<Either<Failure, MealLog?>> getMealLogForDate(DateTime date);

  /// Get meal logs for a date range
  Future<Either<Failure, List<MealLog>>> getMealLogsForDateRange(
      DateTime startDate, DateTime endDate);

  /// Save or update meal log
  Future<Either<Failure, void>> saveMealLog(MealLog mealLog);

  /// Add entry to meal log for today
  Future<Either<Failure, void>> addMealEntry(
      String mealCategory, MealEntry entry);

  /// Remove entry from meal log
  Future<Either<Failure, void>> removeMealEntry(
      DateTime date, String mealCategory, String entryId);

  /// Update meal entry
  Future<Either<Failure, void>> updateMealEntry(
      DateTime date, String mealCategory, String entryId, MealEntry updatedEntry);

  /// Delete entire meal log for a date
  Future<Either<Failure, void>> deleteMealLog(DateTime date);

  /// Get today's meal log
  Future<Either<Failure, MealLog?>> getTodaysMealLog() {
    return getMealLogForDate(DateTime.now());
  }
}
