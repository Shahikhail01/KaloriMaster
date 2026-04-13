import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../meal_log/presentation/bloc/meal_log_cubit.dart';
import '../../../user_profile/presentation/bloc/user_profile_cubit.dart';
import '../../../meal_log/domain/entities/meal_log.dart';
import '../../../user_profile/domain/entities/user_profile.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import 'package:fl_chart/fl_chart.dart';

class EnhancedHomePage extends StatefulWidget {
  const EnhancedHomePage({super.key});

  @override
  State<EnhancedHomePage> createState() => _EnhancedHomePageState();
}

class _EnhancedHomePageState extends State<EnhancedHomePage> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    context.read<MealLogCubit>().loadMealLog(DateTime.now());
    context.read<UserProfileCubit>().loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('KaloriMaster'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/scan-history'),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.push('/profile-setup'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date navigation + greeting
            _buildDateHeader(),
            const SizedBox(height: AppConstants.spacingL),

            // User profile section
            BlocBuilder<UserProfileCubit, UserProfileState>(
              builder: (context, state) {
                if (state is UserProfileLoaded) {
                  return _buildProfileSection(state.profile);
                }
                if (state is UserProfileIncomplete) {
                  return _buildSetupProfileBanner();
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: AppConstants.spacingXl),

            // Daily Progress Ring
            BlocBuilder<MealLogCubit, MealLogState>(
              builder: (context, state) {
                if (state is MealLogLoaded) {
                  return BlocBuilder<UserProfileCubit, UserProfileState>(
                    builder: (context, profileState) {
                      if (profileState is UserProfileLoaded) {
                        return _buildProgressRing(
                          state.mealLog,
                          profileState.profile,
                        );
                      }
                      return _buildProgressRing(state.mealLog, null);
                    },
                  );
                }
                if (state is MealLogEmpty) {
                  return BlocBuilder<UserProfileCubit, UserProfileState>(
                    builder: (context, profileState) {
                      final target = profileState is UserProfileLoaded
                          ? profileState.profile.getTargetCalories()?.toInt() ?? 2000
                          : 2000;
                      return _buildEmptyProgressRing(target);
                    },
                  );
                }
                if (state is MealLogLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: AppConstants.spacingXl),

            // Quick Add Meal Buttons
            _buildQuickAddSection(context),
            const SizedBox(height: AppConstants.spacingXl),

            // Meal Log by Category
            BlocBuilder<MealLogCubit, MealLogState>(
              builder: (context, state) {
                if (state is MealLogLoaded) {
                  return _buildMealByCategory(state.mealLog);
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateHeader() {
    final now = DateTime.now();
    final isToday = _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
    final hour = now.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$greeting!',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              isToday
                  ? 'Today'
                  : '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                setState(() {
                  _selectedDate =
                      _selectedDate.subtract(const Duration(days: 1));
                });
                context.read<MealLogCubit>().loadMealLog(_selectedDate);
              },
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: isToday
                  ? null
                  : () {
                      setState(() {
                        _selectedDate =
                            _selectedDate.add(const Duration(days: 1));
                      });
                      context.read<MealLogCubit>().loadMealLog(_selectedDate);
                    },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSetupProfileBanner() {
    return GestureDetector(
      onTap: () => context.push('/profile-setup'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.spacingM),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
        ),
        child: const Row(
          children: [
            Icon(Icons.person_add, color: AppColors.primary),
            SizedBox(width: AppConstants.spacingM),
            Expanded(
              child: Text(
                'Complete your profile to see personalised calorie targets',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyProgressRing(int target) {
    return Column(
      children: [
        SizedBox(
          height: 240,
          child: Stack(
            children: [
              PieChart(
                PieChartData(
                  startDegreeOffset: -90,
                  sections: [
                    PieChartSectionData(
                      color: AppColors.surfaceVariant,
                      value: 1,
                      radius: 100,
                      showTitle: false,
                    ),
                  ],
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      '0',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Text(
                      'kcal eaten',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$target kcal left',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _MacroSummary(label: 'Protein', value: '0', unit: 'g', color: AppColors.proteinColor),
            _MacroSummary(label: 'Carbs', value: '0', unit: 'g', color: AppColors.carbsColor),
            _MacroSummary(label: 'Fat', value: '0', unit: 'g', color: AppColors.fatColor),
          ],
        ),
      ],
    );
  }

  Widget _buildProfileSection(UserProfile profile) {
    final tdee = profile.calculateTDEE();
    final targetCals = profile.getTargetCalories();
    final bmi = profile.calculateBMI();

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.primary.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ProfileMetric('BMI', bmi?.toStringAsFixed(1) ?? '—'),
              _ProfileMetric('TDEE', tdee?.toStringAsFixed(0) ?? '—'),
              _ProfileMetric('Goal', targetCals?.toStringAsFixed(0) ?? '—'),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Daily target: ${targetCals?.toStringAsFixed(0) ?? '—'} kcal',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRing(MealLog mealLog, UserProfile? profile) {
    final consumed = mealLog.totalCalories.toInt();
    final target = profile?.getTargetCalories()?.toInt() ?? 2000;
    final remaining = (target - consumed).clamp(0, target);
    final isOver = consumed > target;

    return Column(
      children: [
        SizedBox(
          height: 240,
          child: Stack(
            children: [
              PieChart(
                PieChartData(
                  startDegreeOffset: -90,
                  sections: [
                    PieChartSectionData(
                      color: isOver ? AppColors.error : AppColors.primary,
                      value: consumed.toDouble(),
                      radius: 100,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      color: AppColors.surfaceVariant,
                      value: remaining.toDouble().clamp(1, double.infinity),
                      radius: 100,
                      showTitle: false,
                    ),
                  ],
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      consumed.toString(),
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: isOver ? AppColors.error : AppColors.textPrimary,
                      ),
                    ),
                    const Text(
                      'kcal eaten',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isOver
                          ? '${consumed - target} kcal over'
                          : '$remaining kcal left',
                      style: TextStyle(
                        fontSize: 12,
                        color: isOver ? AppColors.error : Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Macro summary
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _MacroSummary(
              label: 'Protein',
              value: mealLog.totalMacros['protein']?.toStringAsFixed(0) ?? '0',
              unit: 'g',
              color: AppColors.proteinColor,
            ),
            _MacroSummary(
              label: 'Carbs',
              value: mealLog.totalMacros['carbs']?.toStringAsFixed(0) ?? '0',
              unit: 'g',
              color: AppColors.carbsColor,
            ),
            _MacroSummary(
              label: 'Fat',
              value: mealLog.totalMacros['fat']?.toStringAsFixed(0) ?? '0',
              unit: 'g',
              color: AppColors.fatColor,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAddSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Add',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.spacingM),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.5,
          crossAxisSpacing: AppConstants.spacingM,
          mainAxisSpacing: AppConstants.spacingM,
          children: [
            _QuickAddButton(
              label: 'Breakfast',
              icon: Icons.breakfast_dining,
              onTap: () => context.push('/menu-scanner'),
            ),
            _QuickAddButton(
              label: 'Lunch',
              icon: Icons.lunch_dining,
              onTap: () => context.push('/menu-scanner'),
            ),
            _QuickAddButton(
              label: 'Dinner',
              icon: Icons.dinner_dining,
              onTap: () => context.push('/menu-scanner'),
            ),
            _QuickAddButton(
              label: 'Snacks',
              icon: Icons.cookie,
              onTap: () => context.push('/menu-scanner'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMealByCategory(MealLog mealLog) {
    final categories = ['breakfast', 'lunch', 'dinner', 'snacks'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Today\'s Meals',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.spacingM),
        ...categories.map((category) {
          final mealCategory = mealLog.getMealCategory(category);
          return _MealCategoryPanel(
            categoryName: category,
            entries: mealCategory.entries,
            totalCalories: mealCategory.totalCalories,
          );
        }),
      ],
    );
  }
}

class _ProfileMetric extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileMetric(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _MacroSummary extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _MacroSummary({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value$unit',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAddButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickAddButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MealCategoryPanel extends StatelessWidget {
  final String categoryName;
  final List<MealEntry> entries;
  final double totalCalories;

  const _MealCategoryPanel({
    required this.categoryName,
    required this.entries,
    required this.totalCalories,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            decoration: const BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppConstants.radiusM),
                topRight: Radius.circular(AppConstants.radiusM),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  categoryName.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${totalCalories.toStringAsFixed(0)} kcal',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppConstants.spacingM),
              child: Text(
                'No items yet',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textHint,
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(AppConstants.spacingM),
              child: Column(
                children: entries
                    .map((entry) => _MealEntryTile(entry: entry))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _MealEntryTile extends StatelessWidget {
  final MealEntry entry;

  const _MealEntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.foodName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (entry.portionMultiplier != 1.0)
                  Text(
                    '×${entry.portionMultiplier.toStringAsFixed(1)}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${entry.scaledCalories.toStringAsFixed(0)} kcal',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
