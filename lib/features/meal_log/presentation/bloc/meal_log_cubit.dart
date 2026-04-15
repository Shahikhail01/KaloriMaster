import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/meal_log.dart';
import '../../domain/repositories/meal_log_repository.dart';

part 'meal_log_state.dart';

/// BLoC Cubit for managing daily meal logs
/// Handles CRUD operations on meals, calorie tracking, and weekly views
class MealLogCubit extends Cubit<MealLogState> {
  final MealLogRepository repository;

  static const String _mealCategories = 'breakfast,lunch,dinner,snacks';
  static const _uuid = Uuid();

  MealLogCubit({required this.repository}) : super(const MealLogInitial());

  /// Load meal log for a specific date
  Future<void> loadMealLog(DateTime date) async {
    emit(const MealLogLoading());
    final result = await repository.getMealLogForDate(date);

    result.fold(
      (failure) => emit(MealLogError(failure.toString())),
      (mealLog) {
        if (mealLog == null) {
          emit(MealLogEmpty(date));
        } else {
          emit(MealLogLoaded(mealLog: mealLog, date: date));
        }
      },
    );
  }

  /// Load meal logs for a week (7 days starting from date)
  Future<void> loadWeekMeals(DateTime startDate) async {
    emit(const MealLogLoading());
    final endDate = startDate.add(const Duration(days: 7));

    final result = await repository.getMealLogsForDateRange(startDate, endDate);

    result.fold(
      (failure) => emit(MealLogError(failure.toString())),
      (mealsForWeek) => emit(
          MealLogWeekLoaded(mealsForWeek: mealsForWeek, startDate: startDate)),
    );
  }

  /// Add a meal entry to today's log
  Future<void> addMealEntry(
    String category,
    String foodName,
    double calories, {
    double? protein,
    double? carbs,
    double? fat,
    String? restaurantName,
    String? healthGrade,
  }) async {
    final entry = MealEntry(
      id: _uuid.v4(),
      foodName: foodName,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      addedAt: DateTime.now(),
      restaurantName: restaurantName,
      healthGrade: healthGrade,
    );

    final result = await repository.addMealEntry(category, entry);

    result.fold(
      (failure) => emit(MealLogError(failure.toString())),
      (_) {
        emit(MealEntryAdded(entry: entry, category: category));
        // Reload today's log
        loadMealLog(DateTime.now());
      },
    );
  }

  /// Remove a meal entry
  Future<void> removeMealEntry(
    DateTime date,
    String category,
    String entryId,
  ) async {
    final result = await repository.removeMealEntry(date, category, entryId);

    result.fold(
      (failure) => emit(MealLogError(failure.toString())),
      (_) => loadMealLog(date),
    );
  }

  /// Update meal entry portion multiplier (for portion size slider)
  Future<void> updateMealEntryPortion(
    DateTime date,
    String category,
    String entryId,
    double newMultiplier,
  ) async {
    // First, get current meal log
    final logResult = await repository.getMealLogForDate(date);

    logResult.fold(
      (failure) => emit(MealLogError(failure.toString())),
      (mealLog) {
        if (mealLog != null) {
          final categoryData = mealLog.getMealCategory(category);
          final entry = categoryData.entries.firstWhere((e) => e.id == entryId);
          final updated = entry.copyWith(portionMultiplier: newMultiplier);

          repository.updateMealEntry(date, category, entryId, updated).then(
            (result) {
              result.fold(
                (failure) => emit(MealLogError(failure.toString())),
                (_) => loadMealLog(date),
              );
            },
          );
        }
      },
    );
  }

  /// Clear all entries for a day
  Future<void> clearMealLog(DateTime date) async {
    final result = await repository.deleteMealLog(date);

    result.fold(
      (failure) => emit(MealLogError(failure.toString())),
      (_) => emit(MealLogEmpty(date)),
    );
  }

  /// Get list of meal categories
  List<String> getMealCategories() => _mealCategories.split(',');
}
