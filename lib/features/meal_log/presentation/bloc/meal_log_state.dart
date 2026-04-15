part of 'meal_log_cubit.dart';

abstract class MealLogState extends Equatable {
  const MealLogState();

  @override
  List<Object?> get props => [];
}

class MealLogInitial extends MealLogState {
  const MealLogInitial();
}

class MealLogLoading extends MealLogState {
  const MealLogLoading();
}

class MealLogLoaded extends MealLogState {
  final MealLog mealLog;
  final DateTime date;

  const MealLogLoaded({required this.mealLog, required this.date});

  @override
  List<Object?> get props => [mealLog, date];
}

class MealLogEmpty extends MealLogState {
  final DateTime date;

  const MealLogEmpty(this.date);

  @override
  List<Object?> get props => [date];
}

class MealLogError extends MealLogState {
  final String message;

  const MealLogError(this.message);

  @override
  List<Object?> get props => [message];
}

class MealEntryAdded extends MealLogState {
  final MealEntry entry;
  final String category;

  const MealEntryAdded({required this.entry, required this.category});

  @override
  List<Object?> get props => [entry, category];
}

class MealLogWeekLoaded extends MealLogState {
  final List<MealLog> mealsForWeek;
  final DateTime startDate;

  const MealLogWeekLoaded(
      {required this.mealsForWeek, required this.startDate});

  @override
  List<Object?> get props => [mealsForWeek, startDate];
}
