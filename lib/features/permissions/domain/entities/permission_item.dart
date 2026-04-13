import 'package:equatable/equatable.dart';

class PermissionItem extends Equatable {
  final String title;
  final String description;
  final String iconPath;
  final bool isGranted;
  final bool isRequired;

  const PermissionItem({
    required this.title,
    required this.description,
    required this.iconPath,
    required this.isGranted,
    required this.isRequired,
  });

  PermissionItem copyWith({bool? isGranted}) {
    return PermissionItem(
      title: title,
      description: description,
      iconPath: iconPath,
      isGranted: isGranted ?? this.isGranted,
      isRequired: isRequired,
    );
  }

  @override
  List<Object?> get props => [title, isGranted, isRequired];
}
