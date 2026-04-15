import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../features/meal_log/presentation/bloc/meal_log_cubit.dart';
import '../../../../features/user_profile/presentation/bloc/user_profile_cubit.dart';
import '../../../../features/discovery/presentation/bloc/discovery_cubit.dart';
import '../../../../features/discovery/domain/entities/saved_meal.dart';
import '../../../../features/discovery/domain/entities/saved_restaurant.dart';
import '../../../menu_scanner/domain/entities/menu_item.dart';
import '../../../../core/theme/app_colors.dart';
import 'dart:ui';

class EnhancedHomePage extends StatefulWidget {
  const EnhancedHomePage({super.key});

  @override
  State<EnhancedHomePage> createState() => _EnhancedHomePageState();
}

class _EnhancedHomePageState extends State<EnhancedHomePage> {
  bool _showMeals = true;

  @override
  void initState() {
    super.initState();
    context.read<MealLogCubit>().loadMealLog(DateTime.now());
    context.read<UserProfileCubit>().loadProfile();
    context.read<DiscoveryCubit>().loadDiscoveryHub();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      endDrawer: _buildDrawer(),
      body: Stack(
        children: [
          // Background Glows
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.1),
              ),
            ),
          ),
          CustomScrollView(
            slivers: [
              _buildModernAppBar(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDailySummaryCard(),
                      const SizedBox(height: 32),
                      _buildSectionHeader('Discovery Hub', () {
                        context.push(AppRoutes.theVault);
                      }),
                      const SizedBox(height: 16),
                      _buildDiscoveryToggle(),
                      const SizedBox(height: 20),
                      _buildDiscoveryContent(),
                      const SizedBox(height: 32),
                      _buildSectionHeader('Meal Log', () {
                        context.push(AppRoutes.scanHistory);
                      }),
                      const SizedBox(height: 12),
                      _buildMealCategories(),
                      const SizedBox(height: 100), // Space for FAB
                    ],
                  ),
                ),
              ),
            ],
          ),
          _buildMagicScannerButton(),
        ],
      ),
    );
  }

  Widget _buildModernAppBar() {
    return SliverAppBar(
      expandedHeight: 100.0,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.background.withValues(alpha: 0.8),
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        titlePadding: const EdgeInsetsDirectional.only(start: 20, bottom: 16),
        title: const Text(
          'Discovery Hub',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.auto_awesome_motion_rounded, color: AppColors.primary, size: 26),
          onPressed: () => context.push(AppRoutes.theVault),
          tooltip: 'The Vault',
        ),
        Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary, size: 28),
            onPressed: () => Scaffold.of(context).openEndDrawer(),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildDiscoveryToggle() {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _toggleButton("Best Meals", _showMeals, () => setState(() => _showMeals = true)),
          ),
          Expanded(
            child: _toggleButton("Top Restaurants", !_showMeals, () => setState(() => _showMeals = false)),
          ),
        ],
      ),
    );
  }

  Widget _toggleButton(String title, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected ? AppColors.primaryGlow(radius: 10, opacity: 0.3) : [],
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppColors.onPrimary : AppColors.textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildDiscoveryContent() {
    return BlocBuilder<DiscoveryCubit, DiscoveryState>(
      builder: (context, state) {
        if (state is DiscoveryLoading) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        if (state is DiscoveryLoaded) {
          final items = _showMeals ? state.meals : state.restaurants;
          if (items.isEmpty) return _buildEmptyDiscovery();

          return SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (context, index) {
                if (_showMeals) {
                  return _buildMealCard(items[index] as SavedMeal);
                } else {
                  return _buildRestaurantCard(items[index] as SavedRestaurant);
                }
              },
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildMealCard(SavedMeal meal) {
    final grade = meal.nutritionInfo.healthGrade ?? 'C';
    final gradeColor = _getGradeColor(grade);

    return GestureDetector(
      onTap: () => context.push(
        AppRoutes.menuItemDetail,
        extra: {
          'item': MenuItem(id: meal.id, name: meal.name),
          'nutrition': meal.nutritionInfo,
          'restaurantName': meal.restaurantName,
        },
      ),
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: gradeColor.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          grade,
                          style: TextStyle(color: gradeColor, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Icon(Icons.bookmark, color: AppColors.primary, size: 20),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    meal.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${meal.nutritionInfo.calories.toInt()} kcal',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    children: (meal.nutritionInfo.tags ?? []).take(2).map((t) => _buildMiniTag(t)).toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRestaurantCard(SavedRestaurant res) {
    return Container(
      width: 220,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.restaurant, color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  res.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            res.healthVerdict ?? "Discovery in progress...",
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Grade: ${res.averageGrade ?? "A"}',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12),
              ),
              const Icon(Icons.arrow_forward_ios, color: AppColors.textHint, size: 14),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniTag(String tag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        tag,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
      ),
    );
  }

  Widget _buildEmptyDiscovery() {
    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.auto_awesome, color: AppColors.textHint, size: 40),
          const SizedBox(height: 12),
          Text(
            "Start scanning to discover ${_showMeals ? 'healthy meals' : 'restaurants'}",
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildMagicScannerButton() {
    return Positioned(
      bottom: 30,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: AppColors.primaryGlow(radius: 20, opacity: 0.4),
          ),
          child: Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => context.push(AppRoutes.scanner),
              customBorder: const CircleBorder(),
              child: const Icon(Icons.camera_alt_rounded, color: AppColors.onPrimary, size: 36),
            ),
          ),
        ),
      ),
    );
  }

  Color _getGradeColor(String grade) {
    switch (grade.toUpperCase()) {
      case 'A': return AppColors.primary;
      case 'B': return AppColors.primaryLight;
      case 'C': return AppColors.accent;
      case 'D': return AppColors.accentDark;
      case 'F': return AppColors.error;
      default: return AppColors.textSecondary;
    }
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppColors.background,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.secondary, AppColors.primary],
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Kalori Master',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Discovery Hub v2.0',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.auto_awesome_motion_rounded, color: AppColors.primary),
            title: const Text('The Vault', style: TextStyle(color: AppColors.textPrimary)),
            onTap: () {
              Navigator.pop(context);
              context.push(AppRoutes.theVault);
            },
          ),
          ListTile(
            leading: const Icon(Icons.history, color: AppColors.accent),
            title: const Text('Scan History', style: TextStyle(color: AppColors.textPrimary)),
            onTap: () {
              Navigator.pop(context);
              context.push(AppRoutes.scanHistory);
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_outline, color: AppColors.textSecondary),
            title: const Text('User Profile', style: TextStyle(color: AppColors.textPrimary)),
            onTap: () {
              Navigator.pop(context);
              context.push(AppRoutes.profileSetup);
            },
          ),
          const Divider(color: AppColors.border),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Logout', style: TextStyle(color: AppColors.error)),
            onTap: () {
              Navigator.pop(context);
              context.go(AppRoutes.login);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDailySummaryCard() {
    return BlocBuilder<UserProfileCubit, UserProfileState>(
      builder: (context, profileState) {
        final dailyGoal = (profileState is UserProfileLoaded)
            ? profileState.profile.getTargetCalories() ?? 2000.0
            : 2000.0;

        return BlocBuilder<MealLogCubit, MealLogState>(
          builder: (context, state) {
            double consumed = 0;
            Map<String, double> macros = {'protein': 0, 'carbs': 0, 'fat': 0};

            if (state is MealLogLoaded) {
              consumed = state.mealLog.totalCalories;
              macros = state.mealLog.totalMacros;
            }

            final remaining = dailyGoal - consumed;
            final percent = (consumed / dailyGoal).clamp(0.0, 1.0);

            return Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.cardShadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildCalorieRing(percent, consumed, dailyGoal),
                            _buildMacroBreakdown(macros),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStat('Remaining', '${remaining.toInt()} kcal',
                                  remaining < 0 ? AppColors.error : AppColors.primary),
                              _buildStat('Daily Goal', '${dailyGoal.toInt()} kcal', AppColors.textSecondary),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCalorieRing(double percent, double consumed, double goal) {
    return SizedBox(
      height: 110,
      width: 110,
      child: Stack(
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 0,
              centerSpaceRadius: 42,
              startDegreeOffset: 270,
              sections: [
                PieChartSectionData(
                  color: AppColors.primary,
                  value: percent * 100,
                  showTitle: false,
                  radius: 8,
                  badgeWidget: Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  ),
                  badgePositionPercentageOffset: 0,
                ),
                PieChartSectionData(
                  color: AppColors.surfaceVariant,
                  value: (1 - percent).clamp(0.0, 1.0) * 100,
                  showTitle: false,
                  radius: 6,
                ),
              ],
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${consumed.toInt()}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                ),
                Text(
                  'KCAL',
                  style: TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroBreakdown(Map<String, double> macros) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMacroLine('Protein', macros['protein']!, Colors.blue),
        const SizedBox(height: 8),
        _buildMacroLine('Carbs', macros['carbs']!, Colors.orange),
        const SizedBox(height: 8),
        _buildMacroLine('Fat', macros['fat']!, Colors.red),
      ],
    );
  }

  Widget _buildMacroLine(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ${value.toInt()}g',
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        Container(
          width: 120,
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: (value / 150).clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.6)]),
                borderRadius: BorderRadius.circular(3),
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4)],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.textHint, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        ),
        TextButton(
          onPressed: onTap,
          child: const Text('View All', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildMealCategories() {
    final categories = ['Breakfast', 'Lunch', 'Dinner', 'Snacks'];
    return BlocBuilder<MealLogCubit, MealLogState>(
      builder: (context, state) {
        if (state is MealLogLoading) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        if (state is MealLogError) {
          return Center(
            child: Column(
              children: [
                const Icon(Icons.error_outline, color: AppColors.error, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Error loading meal log',
                  style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
                ),
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () => context.read<MealLogCubit>().loadMealLog(DateTime.now()),
                  child: const Text('Retry', style: TextStyle(color: AppColors.onPrimary)),
                ),
              ],
            ),
          );
        }

        return Column(
          children: categories.map((cat) {
            final log = (state is MealLogLoaded) ? state.mealLog : null;
            final categoryData = log?.getMealCategory(cat.toLowerCase());
            final totalCal = categoryData?.totalCalories ?? 0;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: ExpansionTile(
                iconColor: AppColors.primary,
                collapsedIconColor: AppColors.textSecondary,
                leading: _getCategoryIcon(cat),
                title: Text(cat, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                subtitle: Text('${totalCal.toInt()} kcal', style: const TextStyle(color: AppColors.textSecondary)),
                children: [
                  if (categoryData != null && categoryData.entries.isNotEmpty)
                    ...categoryData.entries.map((entry) => ListTile(
                          title: Text(entry.foodName, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                          subtitle: Text(
                            '${(entry.scaledProtein ?? 0).toInt()}P • ${(entry.scaledCarbs ?? 0).toInt()}C • ${(entry.scaledFat ?? 0).toInt()}F',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                          trailing: Text('${entry.scaledCalories.toInt()} kcal', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                        ))
                  else
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('No items added yet', style: TextStyle(color: AppColors.textHint)),
                    ),
                  TextButton.icon(
                    onPressed: () => context.push(AppRoutes.scanner),
                    icon: const Icon(Icons.add_circle_outline, color: AppColors.primary, size: 18),
                    label: const Text('Add from Scan', style: TextStyle(color: AppColors.primary, fontSize: 13)),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _getCategoryIcon(String category) {
    switch (category) {
      case 'Breakfast': return const Icon(Icons.wb_sunny_outlined, color: Colors.orange);
      case 'Lunch': return const Icon(Icons.lunch_dining_outlined, color: Colors.green);
      case 'Dinner': return const Icon(Icons.nightlight_round_outlined, color: Colors.indigo);
      case 'Snacks': return const Icon(Icons.cookie_outlined, color: Colors.brown);
      default: return const Icon(Icons.restaurant);
    }
  }
}
