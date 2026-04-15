import '../../domain/entities/nutrition_info.dart';

/// Model for nutrition info with enhanced macro and health data
/// Supports parsing from MiniMax API, local cache JSON, and Nutritionix API
class NutritionInfoModel extends NutritionInfo {
  const NutritionInfoModel({
    required super.foodName,
    required super.calories,
    super.protein,
    super.carbs,
    super.fat,
    super.fiber,
    super.sugar,
    super.sodium,
    super.saturatedFat,
    super.cholesterol,
    super.servingUnit,
    super.servingWeight,
    super.allergens,
    super.cookingMethod,
    super.healthGrade,
    super.aiVerdict,
    super.tags,
  });

  /// Parse from Nutritionix API (legacy format)
  factory NutritionInfoModel.fromNutritionixJson(Map<String, dynamic> json) {
    return NutritionInfoModel(
      foodName: json['food_name'] as String? ?? '',
      calories: (json['nf_calories'] as num?)?.toDouble() ?? 0.0,
      protein: (json['nf_protein'] as num?)?.toDouble(),
      carbs: (json['nf_total_carbohydrate'] as num?)?.toDouble(),
      fat: (json['nf_total_fat'] as num?)?.toDouble(),
      fiber: (json['nf_dietary_fiber'] as num?)?.toDouble(),
      sugar: (json['nf_sugars'] as num?)?.toDouble(),
      sodium: (json['nf_sodium'] as num?)?.toDouble(),
      saturatedFat: (json['nf_saturated_fat'] as num?)?.toDouble(),
      cholesterol: (json['nf_cholesterol'] as num?)?.toDouble(),
      servingUnit: json['serving_unit'] as String?,
      servingWeight: (json['serving_weight_grams'] as num?)?.toDouble(),
    );
  }

  /// Parse from MiniMax API response
  factory NutritionInfoModel.fromMiniMaxJson(Map<String, dynamic> json) {
    return NutritionInfoModel(
      foodName: json['foodName'] as String? ?? json['name'] as String? ?? '',
      calories: (json['calories'] as num?)?.toDouble() ??
          (json['energy'] as num?)?.toDouble() ??
          0.0,
      protein: (json['protein'] as num?)?.toDouble(),
      carbs: (json['carbohydrates'] as num?)?.toDouble() ??
          (json['carbs'] as num?)?.toDouble(),
      fat: (json['fat'] as num?)?.toDouble() ??
          (json['totalFat'] as num?)?.toDouble(),
      fiber: (json['fiber'] as num?)?.toDouble(),
      sugar: (json['sugar'] as num?)?.toDouble() ??
          (json['sugars'] as num?)?.toDouble(),
      sodium: (json['sodium'] as num?)?.toDouble(),
      saturatedFat: (json['saturatedFat'] as num?)?.toDouble(),
      cholesterol: (json['cholesterol'] as num?)?.toDouble(),
      servingUnit: json['servingUnit'] as String?,
      servingWeight: (json['servingWeight'] as num?)?.toDouble(),
      allergens: (json['allergens'] as List<dynamic>?)?.cast<String>(),
      cookingMethod: json['cookingMethod'] as String?,
      healthGrade: json['healthGrade'] as String?,
      aiVerdict: json['aiVerdict'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>(),
    );
  }

  /// Parse from local cache JSON
  factory NutritionInfoModel.fromJson(Map<String, dynamic> json) {
    return NutritionInfoModel(
      foodName: json['foodName'] as String,
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num?)?.toDouble(),
      carbs: (json['carbs'] as num?)?.toDouble(),
      fat: (json['fat'] as num?)?.toDouble(),
      fiber: (json['fiber'] as num?)?.toDouble(),
      sugar: (json['sugar'] as num?)?.toDouble(),
      sodium: (json['sodium'] as num?)?.toDouble(),
      saturatedFat: (json['saturatedFat'] as num?)?.toDouble(),
      cholesterol: (json['cholesterol'] as num?)?.toDouble(),
      servingUnit: json['servingUnit'] as String?,
      servingWeight: (json['servingWeight'] as num?)?.toDouble(),
      allergens: (json['allergens'] as List<dynamic>?)?.cast<String>(),
      cookingMethod: json['cookingMethod'] as String?,
      healthGrade: json['healthGrade'] as String?,
      aiVerdict: json['aiVerdict'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>(),
    );
  }

  /// Create model from domain entity
  factory NutritionInfoModel.fromDomain(NutritionInfo domain) {
    return NutritionInfoModel(
      foodName: domain.foodName,
      calories: domain.calories,
      protein: domain.protein,
      carbs: domain.carbs,
      fat: domain.fat,
      fiber: domain.fiber,
      sugar: domain.sugar,
      sodium: domain.sodium,
      saturatedFat: domain.saturatedFat,
      cholesterol: domain.cholesterol,
      servingUnit: domain.servingUnit,
      servingWeight: domain.servingWeight,
      allergens: domain.allergens,
      cookingMethod: domain.cookingMethod,
      healthGrade: domain.healthGrade,
      aiVerdict: domain.aiVerdict,
      tags: domain.tags,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'foodName': foodName,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
      'saturatedFat': saturatedFat,
      'cholesterol': cholesterol,
      'servingUnit': servingUnit,
      'servingWeight': servingWeight,
      'allergens': allergens,
      'cookingMethod': cookingMethod,
      'healthGrade': healthGrade,
      'aiVerdict': aiVerdict,
      'tags': tags,
    };
  }
}
