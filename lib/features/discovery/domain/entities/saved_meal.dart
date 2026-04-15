import 'package:equatable/equatable.dart';
import '../../../calorie_lookup/domain/entities/nutrition_info.dart';

class SavedMeal extends Equatable {
  final String id;
  final String name;
  final NutritionInfo nutritionInfo;
  final DateTime savedAt;
  final String? restaurantName;
  final String? note;
  final double? rating;

  const SavedMeal({
    required this.id,
    required this.name,
    required this.nutritionInfo,
    required this.savedAt,
    this.restaurantName,
    this.note,
    this.rating,
  });

  @override
  List<Object?> get props => [id, name, nutritionInfo, savedAt, restaurantName, note, rating];
}
