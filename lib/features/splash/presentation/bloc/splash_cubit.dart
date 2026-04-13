import 'package:flutter_bloc/flutter_bloc.dart';
import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(SplashInitial());

  Future<void> initialize() async {
    emit(SplashLoading());
    await Future.delayed(const Duration(seconds: 2));
    // AUTH DISABLED FOR TESTING — go directly to home
    emit(SplashNavigateToHome());
  }
}
