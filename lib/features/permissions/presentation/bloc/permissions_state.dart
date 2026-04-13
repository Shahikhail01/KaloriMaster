import 'package:equatable/equatable.dart';
import '../../domain/entities/permission_item.dart';

abstract class PermissionsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PermissionsInitial extends PermissionsState {}

class PermissionsLoading extends PermissionsState {}

class PermissionsLoaded extends PermissionsState {
  final List<PermissionItem> permissions;

  PermissionsLoaded(this.permissions);

  @override
  List<Object?> get props => [permissions];
}

class PermissionsAllGranted extends PermissionsState {}

class PermissionsError extends PermissionsState {
  final String message;
  PermissionsError(this.message);

  @override
  List<Object?> get props => [message];
}
