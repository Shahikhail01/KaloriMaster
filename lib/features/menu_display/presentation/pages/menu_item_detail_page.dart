import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../menu_scanner/domain/entities/menu_item.dart';
import '../../../calorie_lookup/domain/entities/nutrition_info.dart';
import '../../../calorie_lookup/presentation/bloc/nutrition_cubit.dart';
import '../../../calorie_lookup/presentation/bloc/nutrition_state.dart';
import '../../../calorie_lookup/presentation/widgets/macro_chart_widget.dart';
import '../../../calorie_lookup/presentation/widgets/allergen_warning_widget.dart';
import '../../../calorie_lookup/presentation/widgets/add_to_meal_log_dialog.dart';
import '../../../meal_log/presentation/bloc/meal_log_cubit.dart';
import '../../../discovery/presentation/bloc/discovery_cubit.dart';
import '../../../discovery/domain/entities/saved_meal.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

class MenuItemDetailPage extends StatelessWidget {
  final MenuItem item;
  final NutritionInfo? nutrition;
  final String? restaurantName;

  const MenuItemDetailPage({
    super.key,
    required this.item,
    this.nutrition,
    this.restaurantName,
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
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, item),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (resolvedNutrition != null) ...[
                    _buildVerdictCard(resolvedNutrition),
                    const SizedBox(height: AppConstants.spacingL),
                    _buildNutritionSummary(resolvedNutrition),
                    const SizedBox(height: AppConstants.spacingL),
                    const Text(
                      'The Breakdown',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingM),
                    _buildMacroSection(resolvedNutrition),
                    const SizedBox(height: AppConstants.spacingL),
                    _buildNutrientGrid(context, resolvedNutrition),
                    const SizedBox(height: AppConstants.spacingL),
                    AllergenWarning(nutrition: resolvedNutrition),
                    const SizedBox(height: AppConstants.spacingL),
                    _buildServingInfo(resolvedNutrition),
                    const SizedBox(height: AppConstants.spacingL),
                    _buildActionButtons(context, resolvedNutrition),
                  ] else if (isLoading) ...[
                    _buildLoadingState(),
                  ] else ...[
                    _buildErrorState(errorMessage),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, MenuItem item) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: AppColors.background,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.secondary, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  if (item.price != null)
                    Text(
                      'RM ${item.price!.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerdictCard(NutritionInfo nutrition) {
    final grade = nutrition.healthGrade ?? 'C';
    final gradeColor = _getGradeColor(grade);

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: gradeColor.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: gradeColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  grade,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI VERDICT',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: AppColors.textHint,
                      ),
                    ),
                    Text(
                      'Personalized Health Grade',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          Text(
            nutrition.aiVerdict ?? "Analyzing nutritional profile for ${nutrition.foodName}...",
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          if (nutrition.tags != null && nutrition.tags!.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingM),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: nutrition.tags!.map((tag) => _buildTag(tag)).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTag(String tag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Text(
        tag,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildNutritionSummary(NutritionInfo nutrition) {
    return Row(
      children: [
        _buildSummaryItem('CALORIES', '${nutrition.calories.toInt()}', 'kcal'),
        _buildSummaryDivider(),
        _buildSummaryItem('PROTEIN', '${nutrition.protein?.toInt() ?? 0}', 'g'),
        _buildSummaryDivider(),
        _buildSummaryItem('CARBS', '${nutrition.carbs?.toInt() ?? 0}', 'g'),
        _buildSummaryDivider(),
        _buildSummaryItem('FAT', '${nutrition.fat?.toInt() ?? 0}', 'g'),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value, String unit) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: AppColors.textHint,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryDivider() {
    return Container(
      height: 30,
      width: 1,
      color: AppColors.border,
    );
  }

  Widget _buildMacroSection(NutritionInfo nutrition) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: MacroChart(nutrition: nutrition, size: 200),
      ),
    );
  }

  Widget _buildNutrientGrid(BuildContext context, NutritionInfo nutrition) {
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
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: AppColors.border),
        child: DataTable(
          headingRowHeight: 40,
          horizontalMargin: 16,
          columnSpacing: 20,
          columns: const [
            DataColumn(label: Text('Nutrient', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
            DataColumn(label: Text('% Daily', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          rows: [
            if (nutrition.protein != null) _buildNutrientRow('Protein', nutrition.protein!, 'g', dailyValues['protein']!),
            if (nutrition.carbs != null) _buildNutrientRow('Carbs', nutrition.carbs!, 'g', dailyValues['carbs']!),
            if (nutrition.fat != null) _buildNutrientRow('Fat', nutrition.fat!, 'g', dailyValues['fat']!),
            if (nutrition.fiber != null) _buildNutrientRow('Fiber', nutrition.fiber!, 'g', dailyValues['fiber']!),
            if (nutrition.sugar != null) _buildNutrientRow('Sugar', nutrition.sugar!, 'g', dailyValues['sugar']!),
            if (nutrition.sodium != null) _buildNutrientRow('Sodium', nutrition.sodium!, 'mg', dailyValues['sodium']!),
            if (nutrition.saturatedFat != null) _buildNutrientRow('Sat. Fat', nutrition.saturatedFat!, 'g', dailyValues['saturatedFat']!),
            if (nutrition.cholesterol != null) _buildNutrientRow('Cholesterol', nutrition.cholesterol!, 'mg', dailyValues['cholesterol']!),
          ],
        ),
      ),
    );
  }

  DataRow _buildNutrientRow(String name, double amount, String unit, double dailyValue) {
    final percentage = ((amount / dailyValue) * 100).clamp(0, 999).toInt();
    final color = percentage > 75 ? AppColors.error : percentage > 40 ? AppColors.warning : AppColors.success;

    return DataRow(cells: [
      DataCell(Text(name, style: const TextStyle(color: AppColors.textSecondary))),
      DataCell(Text('${amount.toStringAsFixed(1)}$unit', style: const TextStyle(fontWeight: FontWeight.w600))),
      DataCell(
        Text(
          '$percentage%',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    ]);
  }

  Widget _buildServingInfo(NutritionInfo nutrition) {
    if (nutrition.servingUnit == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Row(
        children: [
          const Icon(Icons.restaurant_menu, size: 18, color: AppColors.textHint),
          const SizedBox(width: 12),
          Text(
            'Serving: ${nutrition.servingUnit}${nutrition.servingWeight != null ? ' (${nutrition.servingWeight}g)' : ''}',
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, NutritionInfo nutrition) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 56,
                child: BlocBuilder<DiscoveryCubit, DiscoveryState>(
                  builder: (context, state) {
                    final savedMeal = state is DiscoveryLoaded
                        ? state.meals.cast<SavedMeal?>().firstWhere(
                              (m) => m?.name == nutrition.foodName,
                              orElse: () => null,
                            )
                        : null;
                    final isSaved = savedMeal != null;

                    return OutlinedButton.icon(
                      onPressed: isSaved
                          ? null
                          : () {
                              final newSavedMeal = SavedMeal(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                name: nutrition.foodName,
                                nutritionInfo: nutrition,
                                savedAt: DateTime.now(),
                                restaurantName: restaurantName,
                              );
                              context.read<DiscoveryCubit>().saveNewMeal(newSavedMeal);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${nutrition.foodName} saved to Vault'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            },
                      icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                      label: Text(isSaved ? 'Saved' : 'Save to Vault'),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: isSaved ? AppColors.textHint : AppColors.primary,
                        ),
                        foregroundColor: isSaved ? AppColors.textHint : AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: AppConstants.spacingM),
            Expanded(
              child: SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: () => _showAddToMealLogDialog(context, nutrition),
                  icon: const Icon(Icons.add_task),
                  label: const Text('Add to Log'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ),
          ],
        ),
        BlocBuilder<DiscoveryCubit, DiscoveryState>(
          builder: (context, state) {
            final savedMeal = state is DiscoveryLoaded
                ? state.meals.cast<SavedMeal?>().firstWhere(
                      (m) => m?.name == nutrition.foodName,
                      orElse: () => null,
                    )
                : null;

            if (savedMeal == null) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppConstants.spacingL),
                const Text(
                  'Your Experience',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingM),
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingM),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppConstants.radiusM),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          final ratingValue = index + 1.0;
                          return IconButton(
                            icon: Icon(
                              (savedMeal.rating ?? 0) >= ratingValue
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: (savedMeal.rating ?? 0) >= ratingValue
                                  ? AppColors.warning
                                  : AppColors.textHint,
                              size: 32,
                            ),
                            onPressed: () {
                              context.read<DiscoveryCubit>().updateMealRating(
                                    savedMeal.id,
                                    ratingValue,
                                    null,
                                  );
                            },
                          );
                        }),
                      ),
                      const SizedBox(height: AppConstants.spacingS),
                      TextField(
                        controller: TextEditingController(text: savedMeal.note),
                        maxLines: 3,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Add a note about this meal...',
                          hintStyle: const TextStyle(color: AppColors.textHint),
                          fillColor: AppColors.surfaceVariant.withValues(alpha: 0.3),
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (value) {
                          context.read<DiscoveryCubit>().updateMealRating(
                                savedMeal.id,
                                savedMeal.rating ?? 0,
                                value,
                              );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        children: [
          SizedBox(height: 100),
          CircularProgressIndicator(),
          SizedBox(height: AppConstants.spacingM),
          Text('AI is analyzing nutrition...', style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildErrorState(String? message) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 100),
          const Icon(Icons.error_outline, size: 48, color: AppColors.error),
          const SizedBox(height: AppConstants.spacingM),
          Text(message ?? 'Failed to load nutrition data', textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Color _getGradeColor(String grade) {
    switch (grade.toUpperCase()) {
      case 'A': return const Color(0xFF00E5A3);
      case 'B': return const Color(0xFF8BC34A);
      case 'C': return const Color(0xFFF59E0B);
      case 'D': return const Color(0xFFF4511E);
      case 'F': return const Color(0xFFE53935);
      default: return Colors.grey;
    }
  }

  void _showAddToMealLogDialog(BuildContext context, NutritionInfo nutrition) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AddToMealLogDialog(
        nutrition: nutrition,
        mealLogCubit: context.read<MealLogCubit>(),
        restaurantName: restaurantName,
      ),
    );
  }
}
