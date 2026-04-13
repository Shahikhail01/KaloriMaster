import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/user_profile_usecases.dart';
import '../../../../core/utils/usecase.dart';

part 'user_profile_state.dart';

/// BLoC Cubit for managing user profile state
/// Handles profile creation, updates, and TDEE calculations
class UserProfileCubit extends Cubit<UserProfileState> {
  final GetUserProfileUseCase getUserProfile;
  final SaveUserProfileUseCase saveUserProfile;
  final IsProfileCompleteUseCase isProfileComplete;

  UserProfileCubit({
    required this.getUserProfile,
    required this.saveUserProfile,
    required this.isProfileComplete,
  }) : super(const UserProfileInitial());

  /// Load existing profile from storage
  Future<void> loadProfile() async {
    emit(const UserProfileLoading());
    final result = await getUserProfile(NoParams());

    result.fold(
      (failure) => emit(UserProfileError(failure.toString())),
      (profile) {
        if (profile == null) {
          emit(const UserProfileIncomplete());
        } else if (profile.isCalculationReady) {
          emit(UserProfileLoaded(profile));
        } else {
          emit(const UserProfileIncomplete());
        }
      },
    );
  }

  /// Save a new or updated profile
  Future<void> updateProfile(UserProfile newProfile) async {
    emit(const UserProfileLoading());
    final result = await saveUserProfile(newProfile);

    result.fold(
      (failure) => emit(UserProfileError(failure.toString())),
      (_) {
        if (newProfile.isCalculationReady) {
          emit(UserProfileLoaded(newProfile));
        } else {
          emit(const UserProfileIncomplete());
        }
      },
    );
  }

  /// Check if profile is complete
  Future<void> checkCompletion() async {
    emit(const UserProfileLoading());
    final result = await isProfileComplete(NoParams());

    result.fold(
      (failure) => emit(UserProfileError(failure.toString())),
      (complete) {
        if (complete) {
          loadProfile();
        } else {
          emit(const UserProfileIncomplete());
        }
      },
    );
  }
}
