import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/user_profile_repository.dart';

class GetUserProfileUseCase implements UseCase<UserProfile?, NoParams> {
  final UserProfileRepository repository;

  GetUserProfileUseCase(this.repository);

  @override
  Future<Either<Failure, UserProfile?>> call(NoParams params) async {
    return repository.getUserProfile();
  }
}

class SaveUserProfileUseCase implements UseCase<void, UserProfile> {
  final UserProfileRepository repository;

  SaveUserProfileUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(UserProfile profile) async {
    return repository.saveUserProfile(profile);
  }
}

class IsProfileCompleteUseCase implements UseCase<bool, NoParams> {
  final UserProfileRepository repository;

  IsProfileCompleteUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) async {
    return repository.isProfileComplete();
  }
}
