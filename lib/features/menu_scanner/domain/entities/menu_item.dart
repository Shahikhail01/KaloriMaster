import 'package:equatable/equatable.dart';

class MenuItem extends Equatable {
  final String id;
  final String name;
  final String? description;
  final double? price;
  final int? estimatedCalories;

  const MenuItem({
    required this.id,
    required this.name,
    this.description,
    this.price,
    this.estimatedCalories,
  });

  @override
  List<Object?> get props => [id, name];
}
