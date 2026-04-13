import '../../domain/entities/nutrition_info.dart';

class NutritionInfoModel extends NutritionInfo {
  const NutritionInfoModel({
    required super.foodName,
    required super.calories,
    super.protein,
    super.carbs,
    super.fat,
    super.fiber,
    super.servingUnit,
    super.servingWeight,
  });

  factory NutritionInfoModel.fromNutritionixJson(Map<String, dynamic> json) {
    return NutritionInfoModel(
      foodName: json['food_name'] as String? ?? '',
      calories: (json['nf_calories'] as num?)?.toDouble() ?? 0.0,
      protein: (json['nf_protein'] as num?)?.toDouble(),
      carbs: (json['nf_total_carbohydrate'] as num?)?.toDouble(),
      fat: (json['nf_total_fat'] as num?)?.toDouble(),
      fiber: (json['nf_dietary_fiber'] as num?)?.toDouble(),
      servingUnit: json['serving_unit'] as String?,
      servingWeight: (json['serving_weight_grams'] as num?)?.toDouble(),
    );
  }

  factory NutritionInfoModel.fromJson(Map<String, dynamic> json) {
    return NutritionInfoModel(
      foodName: json['foodName'] as String,
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num?)?.toDouble(),
      carbs: (json['carbs'] as num?)?.toDouble(),
      fat: (json['fat'] as num?)?.toDouble(),
      fiber: (json['fiber'] as num?)?.toDouble(),
      servingUnit: json['servingUnit'] as String?,
      servingWeight: (json['servingWeight'] as num?)?.toDouble(),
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
      'servingUnit': servingUnit,
      'servingWeight': servingWeight,
    };
  }
}
