import 'package:flutter/material.dart';
import '../../domain/entities/nutrition_info.dart';
import '../../../meal_log/presentation/bloc/meal_log_cubit.dart';
import '../../../../core/theme/app_colors.dart';

/// Dialog to add item to meal log with category and portion selection
class AddToMealLogDialog extends StatefulWidget {
  final NutritionInfo nutrition;
  final MealLogCubit mealLogCubit;
  final String? restaurantName;

  const AddToMealLogDialog({
    super.key,
    required this.nutrition,
    required this.mealLogCubit,
    this.restaurantName,
  });

  @override
  State<AddToMealLogDialog> createState() => _AddToMealLogDialogState();
}

class _AddToMealLogDialogState extends State<AddToMealLogDialog> {
  String _selectedCategory = 'lunch';
  double _portionMultiplier = 1.0;

  @override
  Widget build(BuildContext context) {
    final categories = widget.mealLogCubit.getMealCategories();

    return AlertDialog(
      title: const Text('Add to Meal Log'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.nutrition.foodName,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            // Category dropdown
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Meal Category',
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: categories
                  .map((cat) => DropdownMenuItem(
                        value: cat,
                        child: Text(cat.toUpperCase()),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() => _selectedCategory = value ?? 'lunch');
              },
            ),
            const SizedBox(height: 16),
            // Portion multiplier slider
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Portion Size: ×${_portionMultiplier.toStringAsFixed(1)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Slider(
                  value: _portionMultiplier,
                  min: 0.5,
                  max: 2.0,
                  divisions: 6,
                  label: '×${_portionMultiplier.toStringAsFixed(1)}',
                  onChanged: (value) {
                    setState(() => _portionMultiplier = value);
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _PortionButton(
                      label: '½',
                      multiplier: 0.5,
                      current: _portionMultiplier,
                      onTap: () => setState(() => _portionMultiplier = 0.5),
                    ),
                    _PortionButton(
                      label: '1×',
                      multiplier: 1.0,
                      current: _portionMultiplier,
                      onTap: () => setState(() => _portionMultiplier = 1.0),
                    ),
                    _PortionButton(
                      label: '1.5×',
                      multiplier: 1.5,
                      current: _portionMultiplier,
                      onTap: () => setState(() => _portionMultiplier = 1.5),
                    ),
                    _PortionButton(
                      label: '2×',
                      multiplier: 2.0,
                      current: _portionMultiplier,
                      onTap: () => setState(() => _portionMultiplier = 2.0),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Scaled nutrition summary
            _ScaledNutritionSummary(
              nutrition: widget.nutrition,
              portionMultiplier: _portionMultiplier,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _addToLog,
          child: const Text('Add to Log'),
        ),
      ],
    );
  }

  Future<void> _addToLog() async {
    await widget.mealLogCubit.addMealEntry(
      _selectedCategory,
      widget.nutrition.foodName,
      widget.nutrition.calories * _portionMultiplier,
      protein: widget.nutrition.protein != null
          ? widget.nutrition.protein! * _portionMultiplier
          : null,
      carbs: widget.nutrition.carbs != null
          ? widget.nutrition.carbs! * _portionMultiplier
          : null,
      fat: widget.nutrition.fat != null
          ? widget.nutrition.fat! * _portionMultiplier
          : null,
      restaurantName: widget.restaurantName,
      healthGrade: widget.nutrition.healthGrade,
    );

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Added to $_selectedCategory (×${_portionMultiplier.toStringAsFixed(1)})'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

class _PortionButton extends StatelessWidget {
  final String label;
  final double multiplier;
  final double current;
  final VoidCallback onTap;

  const _PortionButton({
    required this.label,
    required this.multiplier,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = (current - multiplier).abs() < 0.01;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.onPrimary : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _ScaledNutritionSummary extends StatelessWidget {
  final NutritionInfo nutrition;
  final double portionMultiplier;

  const _ScaledNutritionSummary({
    required this.nutrition,
    required this.portionMultiplier,
  });

  @override
  Widget build(BuildContext context) {
    final scaled = nutrition.scaleByPortion(portionMultiplier);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nutritional Summary',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            children: [
              _NutritionTile(
                label: 'Cal',
                value: scaled.calories.toStringAsFixed(0),
              ),
              if (scaled.protein != null)
                _NutritionTile(
                  label: 'Protein',
                  value: scaled.protein!.toStringAsFixed(1),
                  unit: 'g',
                ),
              if (scaled.carbs != null)
                _NutritionTile(
                  label: 'Carbs',
                  value: scaled.carbs!.toStringAsFixed(1),
                  unit: 'g',
                ),
              if (scaled.fat != null)
                _NutritionTile(
                  label: 'Fat',
                  value: scaled.fat!.toStringAsFixed(1),
                  unit: 'g',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NutritionTile extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _NutritionTile({
    required this.label,
    required this.value,
    this.unit = '',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: AppColors.textHint),
          ),
          Text(
            '$value$unit',
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
