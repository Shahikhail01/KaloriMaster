import 'package:equatable/equatable.dart';

abstract class SplashState extends Equatable {
  @override
  List<Object> get props => [];
}

class SplashInitial extends SplashState {}

class SplashLoading extends SplashState {}

class SplashNavigateToPermissions extends SplashState {}

class SplashNavigateToAuth extends SplashState {}

class SplashNavigateToHome extends SplashState {}
