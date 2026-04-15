import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/shared_prefs_service.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final SharedPrefsService _prefsService;

  AuthCubit(this._authRepository, this._prefsService) : super(AuthInitial());

  Future<void> checkAuth() async {
    final user = await _authRepository.getCurrentUser();
    if (user != null) {
      await _prefsService.setUserId(user.uid);
      emit(AuthAuthenticated(user));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> signIn(String email, String password) async {
    emit(AuthLoading());
    final result = await _authRepository.signInWithEmail(
      email: email,
      password: password,
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) async {
        await _prefsService.setUserId(user.uid);
        emit(AuthAuthenticated(user));
      },
    );
  }

  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    final result = await _authRepository.signInWithGoogle();
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) async {
        await _prefsService.setUserId(user.uid);
        emit(AuthAuthenticated(user));
      },
    );
  }

  Future<void> register(String email, String password) async {
    emit(AuthLoading());
    final result = await _authRepository.registerWithEmail(
      email: email,
      password: password,
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) async {
        await _prefsService.setUserId(user.uid);
        emit(AuthAuthenticated(user));
      },
    );
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    await _prefsService.clearUserId();
    emit(AuthUnauthenticated());
  }
}
