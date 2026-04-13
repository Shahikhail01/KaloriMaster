import 'package:equatable/equatable.dart';

class NutritionInfo extends Equatable {
  final String foodName;
  final double calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;
  final String? servingUnit;
  final double? servingWeight;

  const NutritionInfo({
    required this.foodName,
    required this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.fiber,
    this.servingUnit,
    this.servingWeight,
  });

  @override
  List<Object?> get props => [foodName, calories];
}
