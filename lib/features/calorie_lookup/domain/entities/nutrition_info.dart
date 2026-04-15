import 'package:equatable/equatable.dart';

/// Nutrition information entity with enhanced healthy scoring and dietary detection
/// All macro values are in grams, calories in kcal
class NutritionInfo extends Equatable {
  final String foodName;
  final double calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;
  final double? sugar;
  final double? sodium; // in mg
  final double? saturatedFat;
  final double? cholesterol; // in mg
  final String? servingUnit;
  final double? servingWeight; // in grams
  final List<String>? allergens; // ['nuts', 'dairy', 'gluten', 'eggs']
  final String? cookingMethod; // 'grilled', 'fried', 'steamed', 'raw', 'baked'
  final String? healthGrade; // 'A', 'B', 'C', 'D', 'F'
  final String? aiVerdict; // One-sentence summary
  final List<String>? tags; // ['High Protein', 'Keto', etc.]

  const NutritionInfo({
    required this.foodName,
    required this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.fiber,
    this.sugar,
    this.sodium,
    this.saturatedFat,
    this.cholesterol,
    this.servingUnit,
    this.servingWeight,
    this.allergens,
    this.cookingMethod,
    this.healthGrade,
    this.aiVerdict,
    this.tags,
  });

  /// Get color for health grade
  String getGradeColor() {
    switch (healthGrade?.toUpperCase()) {
      case 'A':
        return '#43A047'; // emerald green
      case 'B':
        return '#8BC34A'; // light green
      case 'C':
        return '#FB8C00'; // amber
      case 'D':
        return '#F4511E'; // deep orange
      case 'F':
        return '#E53935'; // ruby red
      default:
        return '#9E9E9E'; // grey
    }
  }

  /// Calculate health score (1-10, where 10 is healthiest)
  /// Based on macros, fiber, sugar, sodium, and saturated fat
  int calculateHealthScore() {
    int score = 10;

    // Penalize high calorie density (>150 kcal per 100g is less healthy)
    if (servingWeight != null && servingWeight! > 0) {
      final caloriesPer100g = (calories / servingWeight!) * 100;
      if (caloriesPer100g > 200) {
        score -= 3;
      } else if (caloriesPer100g > 150) {
        score -= 1;
      }
    }

    // High protein is good
    if (protein != null && protein! > 20) {
      score += 1;
    }

    // High fiber is good
    if (fiber != null && fiber! > 5) {
      score += 1;
    }

    // Penalize sugar
    if (sugar != null) {
      if (sugar! > 20) {
        score -= 3;
      } else if (sugar! > 10) {
        score -= 1;
      }
    }

    // Penalize sodium (>500mg per serving is high)
    if (sodium != null && sodium! > 500) {
      score -= 2;
    }

    // Penalize saturated fat
    if (saturatedFat != null && saturatedFat! > 10) {
      score -= 2;
    }

    // Penalize cholesterol (>100mg per serving is elevated)
    if (cholesterol != null && cholesterol! > 100) {
      score -= 1;
    }

    // Bonus for fried foods being penalty
    if (cookingMethod == 'fried') {
      score -= 2;
    }

    // Cap between 1 and 10
    return score.clamp(1, 10);
  }

  /// Color code for health score: red (<5), orange (5-6), green (>6)
  String getHealthScoreColor() {
    final score = calculateHealthScore();
    if (score < 5) return '#E53935'; // red
    if (score < 7) return '#FB8C00'; // orange
    return '#43A047'; // green
  }

  /// Check if food matches diet type
  bool matchesDiet(String diet) {
    switch (diet.toLowerCase()) {
      case 'keto':
        // Low carb (<5g per 100kcal), high fat
        return (carbs ?? 0) < 5;
      case 'vegan':
        // No animal products (high confidence from allergen/description)
        return (protein ?? 0) > 0 && (allergens?.isEmpty ?? true);
      case 'high-protein':
        // >25g protein typically
        return (protein ?? 0) > 25;
      case 'low-carb':
        return (carbs ?? 0) < 10;
      default:
        return false;
    }
  }

  /// Get calorie density (kcal per 100g)
  double? getCalorieDensity() {
    if (servingWeight == null || servingWeight! <= 0) return null;
    return (calories / servingWeight!) * 100;
  }

  /// Get macro percentages
  Map<String, double>? getMacroPercentages() {
    if (protein == null || carbs == null || fat == null) return null;
    final totalCalories = (protein! * 4) + (carbs! * 4) + (fat! * 9);
    if (totalCalories == 0) return null;
    return {
      'protein': ((protein! * 4) / totalCalories) * 100,
      'carbs': ((carbs! * 4) / totalCalories) * 100,
      'fat': ((fat! * 9) / totalCalories) * 100,
    };
  }

  /// Scale all macros by a portion multiplier (e.g., 0.5, 1.5, 2.0)
  NutritionInfo scaleByPortion(double multiplier) {
    return NutritionInfo(
      foodName: foodName,
      calories: calories * multiplier,
      protein: protein != null ? protein! * multiplier : null,
      carbs: carbs != null ? carbs! * multiplier : null,
      fat: fat != null ? fat! * multiplier : null,
      fiber: fiber != null ? fiber! * multiplier : null,
      sugar: sugar != null ? sugar! * multiplier : null,
      sodium: sodium != null ? sodium! * multiplier : null,
      saturatedFat: saturatedFat != null ? saturatedFat! * multiplier : null,
      cholesterol: cholesterol != null ? cholesterol! * multiplier : null,
      servingUnit: servingUnit,
      servingWeight: servingWeight,
      allergens: allergens,
      cookingMethod: cookingMethod,
    );
  }

  NutritionInfo copyWith({
    String? foodName,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? fiber,
    double? sugar,
    double? sodium,
    double? saturatedFat,
    double? cholesterol,
    String? servingUnit,
    double? servingWeight,
    List<String>? allergens,
    String? cookingMethod,
    String? healthGrade,
    String? aiVerdict,
    List<String>? tags,
  }) {
    return NutritionInfo(
      foodName: foodName ?? this.foodName,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber ?? this.fiber,
      sugar: sugar ?? this.sugar,
      sodium: sodium ?? this.sodium,
      saturatedFat: saturatedFat ?? this.saturatedFat,
      cholesterol: cholesterol ?? this.cholesterol,
      servingUnit: servingUnit ?? this.servingUnit,
      servingWeight: servingWeight ?? this.servingWeight,
      allergens: allergens ?? this.allergens,
      cookingMethod: cookingMethod ?? this.cookingMethod,
      healthGrade: healthGrade ?? this.healthGrade,
      aiVerdict: aiVerdict ?? this.aiVerdict,
      tags: tags ?? this.tags,
    );
  }

  @override
  List<Object?> get props => [
        foodName,
        calories,
        protein,
        carbs,
        fat,
        fiber,
        sugar,
        sodium,
        saturatedFat,
        cholesterol,
        servingUnit,
        servingWeight,
        allergens,
        cookingMethod,
        healthGrade,
        aiVerdict,
        tags,
      ];
}
