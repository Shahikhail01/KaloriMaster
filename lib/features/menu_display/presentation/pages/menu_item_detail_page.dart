import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../menu_scanner/domain/entities/menu_item.dart';
import '../../../calorie_lookup/domain/entities/nutrition_info.dart';
import '../../../calorie_lookup/presentation/bloc/nutrition_cubit.dart';
import '../../../calorie_lookup/presentation/bloc/nutrition_state.dart';
import '../../../calorie_lookup/presentation/widgets/calorie_display_widget.dart';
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
              const Text(
                'Nutrition Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppConstants.spacingM),
              CalorieDisplayWidget(nutrition: resolvedNutrition),
              if (resolvedNutrition.servingUnit != null) ...[
                const SizedBox(height: AppConstants.spacingM),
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
              ],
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
}
