import 'package:flutter/material.dart';
import '../../domain/entities/nutrition_info.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

class CalorieDisplayWidget extends StatelessWidget {
  final NutritionInfo nutrition;
  final bool compact;

  const CalorieDisplayWidget({
    super.key,
    required this.nutrition,
    this.compact = false,
  });

  Color _calorieColor(double cal) {
    if (cal < 300) return AppColors.caloriesLow;
    if (cal < 600) return AppColors.caloriesMedium;
    return AppColors.caloriesHigh;
  }

  @override
  Widget build(BuildContext context) {
    final color = _calorieColor(nutrition.calories);
    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingS, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
          border: Border.all(color: color.withValues(alpha: 0.31)),
        ),
        child: Text(
          '${nutrition.calories.toStringAsFixed(0)} kcal',
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600, color: color),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.local_fire_department, color: color, size: 28),
              const SizedBox(width: 8),
              Text(
                nutrition.calories.toStringAsFixed(0),
                style: TextStyle(
                    fontSize: 36, fontWeight: FontWeight.bold, color: color),
              ),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(top: 14),
                child: Text('kcal',
                    style: TextStyle(
                        fontSize: 16, color: AppColors.textSecondary)),
              ),
            ],
          ),
          if (nutrition.protein != null ||
              nutrition.carbs != null ||
              nutrition.fat != null) ...[
            const Divider(height: AppConstants.spacingL),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                if (nutrition.protein != null)
                  _macroChip(
                      'Protein', nutrition.protein!, AppColors.proteinColor),
                if (nutrition.carbs != null)
                  _macroChip('Carbs', nutrition.carbs!, AppColors.carbsColor),
                if (nutrition.fat != null)
                  _macroChip('Fat', nutrition.fat!, AppColors.fatColor),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _macroChip(String label, double value, Color color) {
    return Column(
      children: [
        Text(
          '${value.toStringAsFixed(1)}g',
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: color),
        ),
        Text(label,
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
