import 'package:hive_ce/hive.dart';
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
  int? healthFocusIndex;

  @HiveField(8)
  DateTime? createdAt;

  @HiveField(9)
  DateTime? updatedAt;

  UserProfileHiveModel({
    this.id,
    this.heightCm,
    this.weightKg,
    this.ageYears,
    this.gender,
    this.activityLevelIndex,
    this.goalIndex,
    this.healthFocusIndex,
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
      healthFocus: healthFocusIndex != null
          ? HealthFocus.values[healthFocusIndex!]
          : null,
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
      healthFocusIndex: entity.healthFocus?.index,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
