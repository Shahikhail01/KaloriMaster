import 'package:equatable/equatable.dart';

/// A single meal entry (food item added to a meal)
class MealEntry extends Equatable {
  final String id;
  final String foodName;
  final double calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double portionMultiplier; // e.g., 0.5, 1.0, 1.5, 2.0
  final DateTime addedAt;
  final String? restaurantName;
  final String? healthGrade;

  const MealEntry({
    required this.id,
    required this.foodName,
    required this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.portionMultiplier = 1.0,
    required this.addedAt,
    this.restaurantName,
    this.healthGrade,
  });

  /// Get macros scaled by portion multiplier
  double get scaledCalories => calories * portionMultiplier;
  double? get scaledProtein =>
      protein != null ? protein! * portionMultiplier : null;
  double? get scaledCarbs => carbs != null ? carbs! * portionMultiplier : null;
  double? get scaledFat => fat != null ? fat! * portionMultiplier : null;

  MealEntry copyWith({
    String? id,
    String? foodName,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? portionMultiplier,
    DateTime? addedAt,
    String? restaurantName,
    String? healthGrade,
  }) {
    return MealEntry(
      id: id ?? this.id,
      foodName: foodName ?? this.foodName,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      portionMultiplier: portionMultiplier ?? this.portionMultiplier,
      addedAt: addedAt ?? this.addedAt,
      restaurantName: restaurantName ?? this.restaurantName,
      healthGrade: healthGrade ?? this.healthGrade,
    );
  }

  @override
  List<Object?> get props => [
        id,
        foodName,
        calories,
        protein,
        carbs,
        fat,
        portionMultiplier,
        addedAt,
        restaurantName,
        healthGrade,
      ];
}

/// A meal category's entries for a single day
class MealLogCategory extends Equatable {
  final String category; // 'breakfast', 'lunch', 'dinner', 'snacks'
  final List<MealEntry> entries;

  const MealLogCategory({
    required this.category,
    required this.entries,
  });

  double get totalCalories =>
      entries.fold(0, (sum, e) => sum + e.scaledCalories);
  double? get totalProtein => entries.isEmpty
      ? null
      : entries.fold<double>(0.0, (sum, e) => sum + (e.scaledProtein ?? 0.0));
  double? get totalCarbs => entries.isEmpty
      ? null
      : entries.fold<double>(0.0, (sum, e) => sum + (e.scaledCarbs ?? 0.0));
  double? get totalFat => entries.isEmpty
      ? null
      : entries.fold<double>(0.0, (sum, e) => sum + (e.scaledFat ?? 0.0));

  MealLogCategory copyWith({
    String? category,
    List<MealEntry>? entries,
  }) {
    return MealLogCategory(
      category: category ?? this.category,
      entries: entries ?? this.entries,
    );
  }

  @override
  List<Object?> get props => [category, entries];
}

/// Daily meal log - stores all meals for a single day
class MealLog extends Equatable {
  final String id;
  final DateTime date; // stored as date only (time zeros out)
  final Map<String, MealLogCategory>
      meals; // 'breakfast', 'lunch', 'dinner', 'snacks'
  final DateTime createdAt;
  final DateTime updatedAt;

  const MealLog({
    required this.id,
    required this.date,
    required this.meals,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get total daily calories
  double get totalCalories =>
      meals.values.fold(0, (sum, m) => sum + m.totalCalories);

  /// Get total daily macros
  Map<String, double> get totalMacros {
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFat = 0;

    for (var meal in meals.values) {
      totalProtein += meal.totalProtein ?? 0;
      totalCarbs += meal.totalCarbs ?? 0;
      totalFat += meal.totalFat ?? 0;
    }

    return {
      'protein': totalProtein,
      'carbs': totalCarbs,
      'fat': totalFat,
    };
  }

  /// Get a specific meal category (or empty if not found)
  MealLogCategory getMealCategory(String category) {
    return meals[category] ??
        MealLogCategory(category: category, entries: const []);
  }

  /// Add entry to a meal category
  MealLog addMealEntry(String category, MealEntry entry) {
    final categories = {...meals};
    final existing = categories[category];

    if (existing != null) {
      categories[category] =
          existing.copyWith(entries: [...existing.entries, entry]);
    } else {
      categories[category] =
          MealLogCategory(category: category, entries: [entry]);
    }

    return copyWith(meals: categories);
  }

  /// Remove entry from a meal category
  MealLog removeMealEntry(String category, String entryId) {
    final categories = {...meals};
    final existing = categories[category];

    if (existing != null) {
      categories[category] = existing.copyWith(
        entries: existing.entries.where((e) => e.id != entryId).toList(),
      );
    }

    return copyWith(meals: categories);
  }

  /// Update entry in a meal category
  MealLog updateMealEntry(String category, String entryId, MealEntry updated) {
    final categories = {...meals};
    final existing = categories[category];

    if (existing != null) {
      categories[category] = existing.copyWith(
        entries:
            existing.entries.map((e) => e.id == entryId ? updated : e).toList(),
      );
    }

    return copyWith(meals: categories);
  }

  MealLog copyWith({
    String? id,
    DateTime? date,
    Map<String, MealLogCategory>? meals,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MealLog(
      id: id ?? this.id,
      date: date ?? this.date,
      meals: meals ?? this.meals,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, date, meals, createdAt, updatedAt];
}
