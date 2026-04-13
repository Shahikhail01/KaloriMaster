import 'package:hive/hive.dart';
import '../../domain/entities/user_profile.dart';

part 'user_profile_hive_model.g.dart';

@HiveType(typeId: 1)
class UserProfileHiveModel {
  @HiveField(0)
  String? id;

  @HiveField(1)
  double? heightCm;

  @HiveField(2)
  double? weightKg;

  @HiveField(3)
  int? ageYears;

  @HiveField(4)
  String? gender;

  @HiveField(5)
  int? activityLevelIndex;

  @HiveField(6)
  int? goalIndex;

  @HiveField(7)
  DateTime? createdAt;

  @HiveField(8)
  DateTime? updatedAt;

  UserProfileHiveModel({
    this.id,
    this.heightCm,
    this.weightKg,
    this.ageYears,
    this.gender,
    this.activityLevelIndex,
    this.goalIndex,
    this.createdAt,
    this.updatedAt,
  });

  /// Convert to domain entity
  UserProfile toDomain() {
    return UserProfile(
      id: id,
      heightCm: heightCm,
      weightKg: weightKg,
      ageYears: ageYears,
      gender: gender,
      activityLevel: activityLevelIndex != null
          ? ActivityLevel.values[activityLevelIndex!]
          : null,
      goal: goalIndex != null ? Goal.values[goalIndex!] : null,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Convert from domain entity
  static UserProfileHiveModel fromDomain(UserProfile entity) {
    return UserProfileHiveModel(
      id: entity.id,
      heightCm: entity.heightCm,
      weightKg: entity.weightKg,
      ageYears: entity.ageYears,
      gender: entity.gender,
      activityLevelIndex: entity.activityLevel?.index,
      goalIndex: entity.goal?.index,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
