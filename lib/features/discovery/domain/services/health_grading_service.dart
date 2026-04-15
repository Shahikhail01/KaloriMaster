import '../../../calorie_lookup/domain/entities/nutrition_info.dart';
import '../../../user_profile/domain/entities/user_profile.dart';

class HealthGradingService {
  String calculateGrade(NutritionInfo nutrition, UserProfile? profile) {
    // Basic scoring based on nutrient density and balance
    int score = 0;

    // Protein content (Higher is generally better for healthy discovery)
    if ((nutrition.protein ?? 0) > 20) {
      score += 2;
    } else if ((nutrition.protein ?? 0) > 10) {
      score += 1;
    }

    // Fiber (Good indicator of healthy whole foods)
    if ((nutrition.fiber ?? 0) > 5) {
      score += 2;
    }

    // Sugar (Negative impact)
    if ((nutrition.sugar ?? 0) > 15) {
      score -= 2;
    } else if ((nutrition.sugar ?? 0) > 7) {
      score -= 1;
    }

    // Saturated Fat (Negative impact)
    if ((nutrition.saturatedFat ?? 0) > 10) score -= 2;

    // Sodium (Negative impact)
    if ((nutrition.sodium ?? 0) > 800) score -= 2;

    // Personalize based on profile goals
    if (profile?.healthFocus != null) {
      switch (profile!.healthFocus!) {
        case HealthFocus.weightLoss:
          if (nutrition.calories < 500) score += 1;
          if (nutrition.calories > 800) score -= 2;
          break;
        case HealthFocus.muscleGain:
          if ((nutrition.protein ?? 0) > 30) score += 2;
          break;
        case HealthFocus.lowSodium:
          if ((nutrition.sodium ?? 0) < 400) score += 2;
          break;
        case HealthFocus.lowSugar:
          if ((nutrition.sugar ?? 0) < 5) score += 2;
          break;
        case HealthFocus.keto:
          if ((nutrition.carbs ?? 0) < 10) score += 2;
          break;
        case HealthFocus.balanced:
          // Default scoring is fairly balanced
          break;
      }
    }

    if (score >= 4) return 'A';
    if (score >= 2) return 'B';
    if (score >= 0) return 'C';
    if (score >= -2) return 'D';
    return 'F';
  }

  String generateVerdict(NutritionInfo nutrition, String grade) {
    final name = nutrition.foodName;
    switch (grade) {
      case 'A':
        return "Excellent choice! $name is nutrient-dense and aligns perfectly with your goals.";
      case 'B':
        return "Solid healthy option. $name provides good nutrition with minor compromises.";
      case 'C':
        return "Average choice. $name is okay occasionally but watch the portions.";
      case 'D':
        return "Proceed with caution. $name is high in some restricted nutrients.";
      case 'F':
        return "Not recommended. $name is highly processed or exceeds healthy limits.";
      default:
        return "Analyzing nutritional profile for $name...";
    }
  }
}
