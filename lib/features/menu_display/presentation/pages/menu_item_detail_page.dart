import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../menu_scanner/domain/entities/menu_item.dart';
import '../../../calorie_lookup/domain/entities/nutrition_info.dart';
import '../../../calorie_lookup/presentation/bloc/nutrition_cubit.dart';
import '../../../calorie_lookup/presentation/bloc/nutrition_state.dart';
import '../../../calorie_lookup/presentation/widgets/macro_chart_widget.dart';
import '../../../calorie_lookup/presentation/widgets/health_score_badge_widget.dart';
import '../../../calorie_lookup/presentation/widgets/allergen_warning_widget.dart';
import '../../../calorie_lookup/presentation/widgets/add_to_meal_log_dialog.dart';
import '../../../meal_log/presentation/bloc/meal_log_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

class MenuItemDetailPage extends StatelessWidget {
  final MenuItem item;
  final NutritionInfo? nutrition;

  const MenuItemDetailPage({
    super.key,
    required this.item,
    this.nutrition,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NutritionCubit, NutritionState>(
      builder: (context, state) {
        final liveNutrition = state is NutritionLoaded
            ? state.nutritionMap[item.name.toLowerCase()]
            : null;
        final errorMessage = state is NutritionError ? state.message : null;
        final isLoading = state is NutritionLoading;

        return _buildScaffold(
          context,
          liveNutrition ?? nutrition,
          errorMessage,
          isLoading,
        );
      },
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    NutritionInfo? resolvedNutrition,
    String? errorMessage,
    bool isLoading,
  ) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(item.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.spacingL),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppConstants.radiusL),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (item.description != null) ...[
                    const SizedBox(height: AppConstants.spacingS),
                    Text(
                      item.description!,
                      style: const TextStyle(
                          fontSize: 14, color: AppColors.textSecondary),
                    ),
                  ],
                  if (item.price != null) ...[
                    const SizedBox(height: AppConstants.spacingS),
                    Row(
                      children: [
                        const Icon(Icons.attach_money,
                            size: 16, color: AppColors.textSecondary),
                        Text(
                          'RM ${item.price!.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),
            if (resolvedNutrition != null) ...[
              // Health Score Badge
              Center(
                child: HealthScoreBadge(nutrition: resolvedNutrition, size: 100),
              ),
              const SizedBox(height: AppConstants.spacingL),

              // Main Nutrition Title
              const Text(
                'Nutrition Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppConstants.spacingM),

              // Macro Chart
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                  border: Border.all(color: AppColors.border),
                ),
                child: Center(
                  child: MacroChart(nutrition: resolvedNutrition, size: 180),
                ),
              ),
              const SizedBox(height: AppConstants.spacingL),

              // Basic Nutrients Table
              _buildNutrientGrid(context, resolvedNutrition),
              const SizedBox(height: AppConstants.spacingL),

              // Allergen Warning
              AllergenWarning(nutrition: resolvedNutrition),
              const SizedBox(height: AppConstants.spacingL),

              // Serving Info
              if (resolvedNutrition.servingUnit != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingM),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppConstants.radiusM),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 8),
                      Text(
                        'Per serving: ${resolvedNutrition.servingUnit}${resolvedNutrition.servingWeight != null ? ' (${resolvedNutrition.servingWeight}g)' : ''}',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingL),
              ],

              // Add to Meal Log Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: () => _showAddToMealLogDialog(context, resolvedNutrition),
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Add to Meal Log'),
                ),
              ),
            ] else if (isLoading) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppConstants.spacingL),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppConstants.radiusL),
                ),
                child: const Column(
                  children: [
                    CircularProgressIndicator(strokeWidth: 2),
                    SizedBox(height: AppConstants.spacingM),
                    Text(
                      'Loading nutrition data...',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppConstants.spacingL),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppConstants.radiusL),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_off,
                        size: 40, color: AppColors.textHint),
                    const SizedBox(height: AppConstants.spacingS),
                    const Text(
                      'Nutrition data unavailable',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    Text(
                      errorMessage ?? 'No nutrition match was found for this item.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Build a grid of nutrient information with daily value percentages
  Widget _buildNutrientGrid(BuildContext context, NutritionInfo nutrition) {
    // Assume standard daily values for adults
    const dailyValues = {
      'protein': 50.0,
      'carbs': 300.0,
      'fat': 78.0,
      'fiber': 25.0,
      'sugar': 50.0,
      'sodium': 2300.0,
      'saturatedFat': 20.0,
      'cholesterol': 300.0,
    };

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(color: AppColors.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor:
              WidgetStateColor.resolveWith((states) => AppColors.surfaceVariant),
          columns: const [
            DataColumn(label: Text('Nutrient')),
            DataColumn(label: Text('Amount'), numeric: true),
            DataColumn(label: Text('% Daily')),
          ],
          rows: [
            if (nutrition.protein != null)
              _buildNutrientRow(
                'Protein',
                nutrition.protein!,
                'g',
                dailyValues['protein']!,
              ),
            if (nutrition.carbs != null)
              _buildNutrientRow(
                'Carbs',
                nutrition.carbs!,
                'g',
                dailyValues['carbs']!,
              ),
            if (nutrition.fat != null)
              _buildNutrientRow(
                'Fat',
                nutrition.fat!,
                'g',
                dailyValues['fat']!,
              ),
            if (nutrition.fiber != null)
              _buildNutrientRow(
                'Fiber',
                nutrition.fiber!,
                'g',
                dailyValues['fiber']!,
              ),
            if (nutrition.sugar != null)
              _buildNutrientRow(
                'Sugar',
                nutrition.sugar!,
                'g',
                dailyValues['sugar']!,
              ),
            if (nutrition.sodium != null)
              _buildNutrientRow(
                'Sodium',
                nutrition.sodium!,
                'mg',
                dailyValues['sodium']!,
              ),
            if (nutrition.saturatedFat != null)
              _buildNutrientRow(
                'Sat. Fat',
                nutrition.saturatedFat!,
                'g',
                dailyValues['saturatedFat']!,
              ),
            if (nutrition.cholesterol != null)
              _buildNutrientRow(
                'Cholesterol',
                nutrition.cholesterol!,
                'mg',
                dailyValues['cholesterol']!,
              ),
          ],
        ),
      ),
    );
  }

  /// Create a nutrient data row with daily value percentage
  DataRow _buildNutrientRow(
    String name,
    double amount,
    String unit,
    double dailyValue,
  ) {
    final percentage = ((amount / dailyValue) * 100).clamp(0, 999).toStringAsFixed(0);
    final percentNum = int.parse(percentage);
    final color = percentNum > 75
        ? AppColors.error
        : percentNum > 50
            ? AppColors.warning
            : AppColors.success;

    return DataRow(cells: [
      DataCell(Text(name)),
      DataCell(Text('${amount.toStringAsFixed(1)}$unit')),
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: color),
          ),
          child: Text(
            '$percentage%',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 11,
            ),
          ),
        ),
      ),
    ]);
  }

  /// Show dialog to add food to meal log
  void _showAddToMealLogDialog(BuildContext context, NutritionInfo nutrition) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AddToMealLogDialog(
        nutrition: nutrition,
        mealLogCubit: context.read<MealLogCubit>(),
      ),
    );
  }
}
