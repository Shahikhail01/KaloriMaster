import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/usecase.dart';
import '../../../scan_history/domain/repositories/scan_history_repository.dart';
import '../../../meal_log/domain/repositories/meal_log_repository.dart';
import '../../domain/entities/saved_meal.dart';
import '../../domain/entities/saved_restaurant.dart';
import '../../domain/usecases/discovery_usecases.dart';

part 'discovery_state.dart';

class DiscoveryCubit extends Cubit<DiscoveryState> {
  final GetSavedMealsUseCase getSavedMeals;
  final GetSavedRestaurantsUseCase getSavedRestaurants;
  final SaveMealUseCase saveMeal;
  final SaveRestaurantUseCase saveRestaurant;
  final DeleteMealUseCase deleteMeal;
  final DeleteRestaurantUseCase deleteRestaurant;
  final ScanHistoryRepository scanHistoryRepository;
  final MealLogRepository mealLogRepository;

  DiscoveryCubit({
    required this.getSavedMeals,
    required this.getSavedRestaurants,
    required this.saveMeal,
    required this.saveRestaurant,
    required this.deleteMeal,
    required this.deleteRestaurant,
    required this.scanHistoryRepository,
    required this.mealLogRepository,
  }) : super(DiscoveryInitial());

  Future<void> loadDiscoveryHub() async {
    emit(DiscoveryLoading());

    final mealsResult = await getSavedMeals(NoParams());
    final restaurantsResult = await getSavedRestaurants(NoParams());

    mealsResult.fold(
      (failure) => emit(DiscoveryError(failure.message)),
      (meals) {
        restaurantsResult.fold(
          (failure) => emit(DiscoveryError(failure.message)),
          (restaurants) async {
            // After loading base data, calculate analytics and top restaurants
            final currentState = DiscoveryLoaded(
              meals: meals,
              restaurants: restaurants,
            );
            emit(currentState);

            // Trigger background calculation of analytics and top venues
            await _calculateDiscoveryInsights(currentState);
          },
        );
      },
    );
  }

  Future<void> _calculateDiscoveryInsights(DiscoveryLoaded state) async {
    // 1. Get scan history
    final scansResult = await scanHistoryRepository.getAllScanHistory();

    // 2. Get meal logs for the last 30 days
    final endDate = DateTime.now();
    final startDate = endDate.subtract(const Duration(days: 30));
    final logsResult = await mealLogRepository.getMealLogsForDateRange(startDate, endDate);

    scansResult.fold(
      (failure) => null,
      (scans) {
        logsResult.fold(
          (failure) => null,
          (logs) {
            final allEntries = logs.expand((log) => log.meals.values.expand((cat) => cat.entries)).toList();

            // --- Calculate Analytics ---
            final analytics = <String, dynamic>{};

            // Weekly Average Grade
            if (allEntries.isNotEmpty) {
              final grades = allEntries.where((e) => e.healthGrade != null).map((e) => e.healthGrade!).toList();
              if (grades.isNotEmpty) {
                analytics['weeklyAverageGrade'] = _calculateAverageGrade(grades);
                analytics['totalLoggedMeals'] = allEntries.length;

                // Grade distribution
                final distribution = <String, int>{};
                for (final g in grades) {
                  distribution[g] = (distribution[g] ?? 0) + 1;
                }
                analytics['gradeDistribution'] = distribution;

                // Health Trends (Daily Average Grade for last 7 days)
                final trends = <Map<String, dynamic>>[];
                for (int i = 6; i >= 0; i--) {
                  final date = DateTime.now().subtract(Duration(days: i));
                  final dayEntries = allEntries.where((e) =>
                    e.addedAt.year == date.year &&
                    e.addedAt.month == date.month &&
                    e.addedAt.day == date.day
                  ).toList();

                  if (dayEntries.isNotEmpty) {
                    final dayGrades = dayEntries.where((e) => e.healthGrade != null).map((e) => e.healthGrade!).toList();
                    if (dayGrades.isNotEmpty) {
                      final avg = _calculateAverageGrade(dayGrades);
                      trends.add({
                        'date': date,
                        'grade': avg,
                        'score': _getGradeScore(avg),
                      });
                    } else {
                      trends.add({'date': date, 'grade': null, 'score': 0});
                    }
                  } else {
                    trends.add({'date': date, 'grade': null, 'score': 0});
                  }
                }
                analytics['healthTrends'] = trends;
              }
            }

            // --- Calculate Top Restaurants ---
            final restaurantNames = scans.map((s) => s.restaurantName).toSet();
            final List<SavedRestaurant> topVenues = [];

            for (final name in restaurantNames) {
              final restaurantMeals = allEntries.where((e) => e.restaurantName == name).toList();
              if (restaurantMeals.isEmpty) continue;

              final grades = restaurantMeals.where((e) => e.healthGrade != null).map((e) => e.healthGrade!).toList();
              final avgGrade = grades.isNotEmpty ? _calculateAverageGrade(grades) : 'C';

              topVenues.add(SavedRestaurant(
                id: 'top-$name',
                name: name,
                address: 'Discovery Hub Insight',
                savedAt: DateTime.now(),
                averageGrade: avgGrade,
                healthVerdict: 'You have logged ${restaurantMeals.length} meals here with an average grade of $avgGrade.',
                availableTags: restaurantMeals.any((e) => e.healthGrade == 'A') ? const ['Healthy Choice'] : const [],
              ));
            }

            topVenues.sort((a, b) {
              final aCount = allEntries.where((e) => e.restaurantName == a.name).length;
              final bCount = allEntries.where((e) => e.restaurantName == b.name).length;
              return bCount.compareTo(aCount);
            });

            // Merge with explicitly saved restaurants
            final mergedRestaurants = [...state.restaurants];
            for (final top in topVenues) {
              if (!mergedRestaurants.any((r) => r.name == top.name)) {
                mergedRestaurants.add(top);
              }
            }

            emit(state.copyWith(
              restaurants: mergedRestaurants,
              analytics: analytics,
            ));
          },
        );
      },
    );
  }

  int _getGradeScore(String grade) {
    final scoreMap = {'A': 5, 'B': 4, 'C': 3, 'D': 2, 'F': 1};
    return scoreMap[grade.toUpperCase()] ?? 0;
  }

  String _calculateAverageGrade(List<String> grades) {
    final scoreMap = {'A': 5, 'B': 4, 'C': 3, 'D': 2, 'F': 1};
    final reverseScoreMap = {5: 'A', 4: 'B', 3: 'C', 2: 'D', 1: 'F'};
    final totalScore = grades.map((g) => scoreMap[g] ?? 3).reduce((a, b) => a + b);
    final avgScore = (totalScore / grades.length).round().clamp(1, 5);
    return reverseScoreMap[avgScore] ?? 'C';
  }

  Future<void> refreshTopRestaurants() async {
    final state = this.state;
    if (state is DiscoveryLoaded) {
      await _calculateDiscoveryInsights(state);
    }
  }

  Future<void> saveNewMeal(SavedMeal meal) async {
    final result = await saveMeal(meal);
    result.fold(
      (failure) => emit(DiscoveryError(failure.message)),
      (_) => loadDiscoveryHub(),
    );
  }

  Future<void> updateMealRating(String mealId, double rating, String? note) async {
    final state = this.state;
    if (state is DiscoveryLoaded) {
      final mealIndex = state.meals.indexWhere((m) => m.id == mealId);
      if (mealIndex != -1) {
        final meal = state.meals[mealIndex];
        final updatedMeal = SavedMeal(
          id: meal.id,
          name: meal.name,
          nutritionInfo: meal.nutritionInfo,
          savedAt: meal.savedAt,
          restaurantName: meal.restaurantName,
          note: note ?? meal.note,
          rating: rating,
        );
        await saveMeal(updatedMeal);
        loadDiscoveryHub();
      }
    }
  }

  Future<void> saveNewRestaurant(SavedRestaurant restaurant) async {
    final result = await saveRestaurant(restaurant);
    result.fold(
      (failure) => emit(DiscoveryError(failure.message)),
      (_) => loadDiscoveryHub(),
    );
  }

  Future<void> removeMeal(String mealId) async {
    final result = await deleteMeal(mealId);
    result.fold(
      (failure) => emit(DiscoveryError(failure.message)),
      (_) => loadDiscoveryHub(),
    );
  }

  Future<void> removeRestaurant(String restaurantId) async {
    final result = await deleteRestaurant(restaurantId);
    result.fold(
      (failure) => emit(DiscoveryError(failure.message)),
      (_) => loadDiscoveryHub(),
    );
  }
}
