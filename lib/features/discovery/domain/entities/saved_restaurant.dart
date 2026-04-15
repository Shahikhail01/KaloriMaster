import 'package:equatable/equatable.dart';

class SavedRestaurant extends Equatable {
  final String id;
  final String name;
  final String address;
  final String? cuisine;
  final DateTime savedAt;
  final String? healthVerdict;
  final String? averageGrade;
  final List<String> availableTags;

  const SavedRestaurant({
    required this.id,
    required this.name,
    required this.address,
    this.cuisine,
    required this.savedAt,
    this.healthVerdict,
    this.averageGrade,
    this.availableTags = const [],
  });

  @override
  List<Object?> get props => [
        id,
        name,
        address,
        cuisine,
        savedAt,
        healthVerdict,
        averageGrade,
        availableTags,
      ];
}
