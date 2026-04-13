import 'package:equatable/equatable.dart';
import '../../domain/entities/nutrition_info.dart';

abstract class NutritionState extends Equatable {
  @override
  List<Object?> get props => [];
}

class NutritionInitial extends NutritionState {}

class NutritionLoading extends NutritionState {}

class NutritionLoaded extends NutritionState {
  final Map<String, NutritionInfo> nutritionMap;

  NutritionLoaded(this.nutritionMap);

  @override
  List<Object?> get props => [nutritionMap];
}

class NutritionError extends NutritionState {
  final String message;
  NutritionError(this.message);

  @override
  List<Object?> get props => [message];
}
