part of 'discovery_cubit.dart';

abstract class DiscoveryState extends Equatable {
  const DiscoveryState();
  @override
  List<Object> get props => [];
}

class DiscoveryInitial extends DiscoveryState {}

class DiscoveryLoading extends DiscoveryState {}

class DiscoveryLoaded extends DiscoveryState {
  final List<SavedMeal> meals;
  final List<SavedRestaurant> restaurants;
  final Map<String, dynamic>? analytics;

  const DiscoveryLoaded({
    required this.meals,
    required this.restaurants,
    this.analytics,
  });

  @override
  List<Object> get props => [meals, restaurants, analytics ?? {}];

  DiscoveryLoaded copyWith({
    List<SavedMeal>? meals,
    List<SavedRestaurant>? restaurants,
    Map<String, dynamic>? analytics,
  }) {
    return DiscoveryLoaded(
      meals: meals ?? this.meals,
      restaurants: restaurants ?? this.restaurants,
      analytics: analytics ?? this.analytics,
    );
  }
}

class DiscoveryError extends DiscoveryState {
  final String message;
  const DiscoveryError(this.message);

  @override
  List<Object> get props => [message];
}
