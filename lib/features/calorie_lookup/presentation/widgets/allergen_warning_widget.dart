import 'package:flutter/material.dart';
import '../../domain/entities/nutrition_info.dart';
import '../../../../core/theme/app_colors.dart';

/// Displays allergen warnings for the food item
class AllergenWarning extends StatelessWidget {
  final NutritionInfo nutrition;

  const AllergenWarning({super.key, required this.nutrition});

  @override
  Widget build(BuildContext context) {
    final allergens = nutrition.allergens ?? [];

    if (allergens.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.1),
          border: Border.all(color: AppColors.success, width: 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success, size: 18),
            SizedBox(width: 8),
            Text(
              'No known allergens detected',
              style: TextStyle(color: AppColors.success, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        border: Border.all(color: AppColors.warning, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber, color: AppColors.warning, size: 18),
              SizedBox(width: 8),
              Text(
                'Contains allergens:',
                style: TextStyle(
                  color: AppColors.warning,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: allergens
                .map(
                  (allergen) => Chip(
                    label: Text(allergen.toUpperCase()),
                    backgroundColor: AppColors.warning.withValues(alpha: 0.2),
                    side: const BorderSide(color: AppColors.warning),
                    labelPadding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
