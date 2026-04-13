import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_profile.dart';

/// Repository interface for user profile management
/// Handles CRUD operations and persistent storage
abstract class UserProfileRepository {
  /// Get current user profile
  Future<Either<Failure, UserProfile?>> getUserProfile();

  /// Save or update user profile
  Future<Either<Failure, void>> saveUserProfile(UserProfile profile);

  /// Delete user profile
  Future<Either<Failure, void>> deleteUserProfile();

  /// Check if user has completed profile setup
  Future<Either<Failure, bool>> isProfileComplete();
}
