import 'package:equatable/equatable.dart';
import '../../domain/entities/menu.dart';

abstract class ScannerState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ScannerInitial extends ScannerState {}

class ScannerCameraReady extends ScannerState {}

class ScannerScanning extends ScannerState {}

class ScannerSuccess extends ScannerState {
  final Menu menu;
  ScannerSuccess(this.menu);

  @override
  List<Object?> get props => [menu];
}

class ScannerError extends ScannerState {
  final String message;
  ScannerError(this.message);

  @override
  List<Object?> get props => [message];
}
