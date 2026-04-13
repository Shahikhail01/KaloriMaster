import 'package:equatable/equatable.dart';
import '../../../menu_scanner/domain/entities/menu.dart';

abstract class MenuDisplayState extends Equatable {
  @override
  List<Object?> get props => [];
}

class MenuDisplayInitial extends MenuDisplayState {}

class MenuDisplayLoading extends MenuDisplayState {}

class MenuDisplayLoaded extends MenuDisplayState {
  final List<Menu> menus;
  MenuDisplayLoaded(this.menus);

  @override
  List<Object?> get props => [menus];
}

class MenuDisplayError extends MenuDisplayState {
  final String message;
  MenuDisplayError(this.message);

  @override
  List<Object?> get props => [message];
}
