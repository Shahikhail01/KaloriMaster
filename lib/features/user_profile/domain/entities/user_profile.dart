import 'package:equatable/equatable.dart';

enum ActivityLevel {
  sedentary('1.2'),
  lightlyActive('1.375'),
  moderatelyActive('1.55'),
  veryActive('1.725'),
  extremelyActive('1.9');

  final String multiplier;
  const ActivityLevel(this.multiplier);
}

enum Goal {
  loseFat('0.85'),
  maintain('1.0'),
  gainMuscle('1.15');

  final String calorieMultiplier;
  const Goal(this.calorieMultiplier);
}

enum HealthFocus {
  weightLoss,
  muscleGain,
  lowSodium,
  lowSugar,
  keto,
  balanced,
}

/// User profile entity - immutable, SOLID-compliant
/// Stores user biometrics and fitness goals for personalized nutrition targets
class UserProfile extends Equatable {
  final String? id;
  final double? heightCm;
  final double? weightKg;
  final int? ageYears;
  final String? gender; // 'M' or 'F'
  final ActivityLevel? activityLevel;
  final Goal? goal;
  final HealthFocus? healthFocus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserProfile({
    this.id,
    this.heightCm,
    this.weightKg,
    this.ageYears,
    this.gender,
    this.activityLevel,
    this.goal,
    this.healthFocus,
    this.createdAt,
    this.updatedAt,
  });

  /// Calculate BMI (weight in kg / (height in m)^2)
  double? calculateBMI() {
    if (heightCm == null || weightKg == null) return null;
    final heightM = heightCm! / 100;
    return weightKg! / (heightM * heightM);
  }

  /// Get BMI category: Underweight (<18.5), Normal (18.5-24.9), Overweight (25-29.9), Obese (≥30)
  String? getBMICategory() {
    final bmi = calculateBMI();
    if (bmi == null) return null;
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal weight';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  /// Calculate ideal weight range (Normal BMI: 18.5-24.9)
  Map<String, double>? getIdealWeightRange() {
    if (heightCm == null) return null;
    final heightM = heightCm! / 100;
    final minIdeal = 18.5 * (heightM * heightM);
    final maxIdeal = 24.9 * (heightM * heightM);
    return {'min': minIdeal, 'max': maxIdeal};
  }

  /// Calculate Basal Metabolic Rate using Mifflin-St Jeor equation
  /// Returns null if required data is missing
  double? calculateBMR() {
    if (heightCm == null ||
        weightKg == null ||
        ageYears == null ||
        gender == null) {
      return null;
    }

    const double maleConstant = 5;
    const double femaleConstant = -161;
    const double weightMultiplier = 10;
    const double heightMultiplier = 6.25;
    const double ageMultiplier = 5;

    if (gender == 'M') {
      return (weightMultiplier * weightKg!) +
          (heightMultiplier * heightCm!) -
          (ageMultiplier * ageYears!) +
          maleConstant;
    } else {
      return (weightMultiplier * weightKg!) +
          (heightMultiplier * heightCm!) -
          (ageMultiplier * ageYears!) +
          femaleConstant;
    }
  }

  /// Calculate Total Daily Energy Expenditure (TDEE)
  /// TDEE = BMR × Activity Level multiplier
  double? calculateTDEE() {
    final bmr = calculateBMR();
    if (bmr == null || activityLevel == null) return null;
    return bmr * double.parse(activityLevel!.multiplier);
  }

  /// Calculate target daily calories based on goal
  /// Lose fat: TDEE × 0.85, Maintain: TDEE × 1.0, Gain muscle: TDEE × 1.15
  double? getTargetCalories() {
    final tdee = calculateTDEE();
    if (tdee == null || goal == null) return null;
    return tdee * double.parse(goal!.calorieMultiplier);
  }

  /// Calculate macro targets based on goal
  /// Returns map with keys: 'protein', 'carbs', 'fat' (in grams)
  /// Default: High protein for muscle gain, moderate carbs, balanced fats
  Map<String, double>? getTargetMacros() {
    final calories = getTargetCalories();
    if (calories == null) return null;

    final protein =
        goal == Goal.gainMuscle ? calories * 0.3 / 4 : calories * 0.25 / 4;
    final fat = calories * 0.25 / 9;
    final carbs = (calories - (protein * 4) - (fat * 9)) / 4;

    return {
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
    };
  }

  /// Check if profile is complete enough for TDEE calculations
  bool get isCalculationReady =>
      heightCm != null &&
      weightKg != null &&
      ageYears != null &&
      gender != null &&
      activityLevel != null &&
      goal != null;

  /// Create a copy with updated fields
  UserProfile copyWith({
    String? id,
    double? heightCm,
    double? weightKg,
    int? ageYears,
    String? gender,
    ActivityLevel? activityLevel,
    Goal? goal,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      ageYears: ageYears ?? this.ageYears,
      gender: gender ?? this.gender,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        heightCm,
        weightKg,
        ageYears,
        gender,
        activityLevel,
        goal,
        createdAt,
        updatedAt,
      ];
}
