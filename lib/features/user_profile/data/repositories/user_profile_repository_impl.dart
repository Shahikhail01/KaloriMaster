import 'package:dartz/dartz.dart';
import 'package:hive_ce/hive.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../models/user_profile_hive_model.dart';

/// Local datasource for user profile (Hive-based)
abstract class UserProfileLocalDataSource {
  Future<UserProfileHiveModel?> getUserProfile();
  Future<void> saveUserProfile(UserProfileHiveModel model);
  Future<void> deleteUserProfile();
}

class UserProfileLocalDataSourceImpl implements UserProfileLocalDataSource {
  static const String boxName = 'user_profile';
  static const String profileKey = 'current_profile';

  final HiveInterface hive;

  UserProfileLocalDataSourceImpl(this.hive);

  @override
  Future<UserProfileHiveModel?> getUserProfile() async {
    try {
      final box = await hive.openBox<UserProfileHiveModel>(boxName);
      return box.get(profileKey);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> saveUserProfile(UserProfileHiveModel model) async {
    try {
      final box = await hive.openBox<UserProfileHiveModel>(boxName);
      await box.put(profileKey, model);
    } catch (e) {
      throw Exception('Failed to save user profile: $e');
    }
  }

  @override
  Future<void> deleteUserProfile() async {
    try {
      final box = await hive.openBox<UserProfileHiveModel>(boxName);
      await box.delete(profileKey);
    } catch (e) {
      throw Exception('Failed to delete user profile: $e');
    }
  }
}

/// Repository implementation for UserProfileRepository
class UserProfileRepositoryImpl implements UserProfileRepository {
  final UserProfileLocalDataSource localDataSource;

  UserProfileRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, UserProfile?>> getUserProfile() async {
    try {
      final model = await localDataSource.getUserProfile();
      return Right(model?.toDomain());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveUserProfile(UserProfile profile) async {
    try {
      final model = UserProfileHiveModel.fromDomain(profile);
      await localDataSource.saveUserProfile(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUserProfile() async {
    try {
      await localDataSource.deleteUserProfile();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isProfileComplete() async {
    try {
      final profileEither = await getUserProfile();
      return profileEither.fold(
        (failure) => const Right(false),
        (profile) => Right(profile?.isCalculationReady ?? false),
      );
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
