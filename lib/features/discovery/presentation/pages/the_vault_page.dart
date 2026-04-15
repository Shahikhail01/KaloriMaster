import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../calorie_lookup/domain/entities/nutrition_info.dart';
import '../../../menu_scanner/domain/entities/menu_item.dart';
import '../bloc/discovery_cubit.dart';

class TheVaultPage extends StatefulWidget {
  const TheVaultPage({super.key});

  @override
  State<TheVaultPage> createState() => _TheVaultPageState();
}

class _TheVaultPageState extends State<TheVaultPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    context.read<DiscoveryCubit>().loadDiscoveryHub();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAnalyticsTab(),
                _buildSavedMealsTab(),
                _buildSavedRestaurantsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary),
        onPressed: () => context.pop(),
      ),
      title: const Text(
        'The Vault',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
      ),
      bottom: TabBar(
        controller: _tabController,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textHint,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        tabs: const [
          Tab(text: 'Analytics'),
          Tab(text: 'Meals'),
          Tab(text: 'Restaurants'),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return BlocBuilder<DiscoveryCubit, DiscoveryState>(
      builder: (context, state) {
        if (state is DiscoveryLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final analytics = state is DiscoveryLoaded ? state.analytics : null;

        if (analytics == null || (analytics['totalLoggedMeals'] ?? 0) == 0) {
          return _buildEmptyState(
            Icons.bar_chart,
            'No analytics available',
            'Log some meals to see your health trends and average grades.',
          );
        }

        final avgGrade = analytics['weeklyAverageGrade'] as String? ?? 'C';
        final totalMeals = analytics['totalLoggedMeals'] as int? ?? 0;
        final gradeColor = _getGradeColor(avgGrade);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAnalyticsCard(
                title: 'Weekly Health Grade',
                value: avgGrade,
                subtitle: 'Based on $totalMeals logged meals',
                valueColor: gradeColor,
                isGrade: true,
              ),
              const SizedBox(height: AppConstants.spacingM),
              const Text(
                'Grade Distribution',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              _buildGradeDistribution(analytics['gradeDistribution'] as Map<String, int>? ?? {}),
              const SizedBox(height: 32),
              const Text(
                'Health Trends (7 Days)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              _buildHealthTrendsChart(analytics['healthTrends'] as List<dynamic>? ?? []),
              const SizedBox(height: 32),
              _buildInsightCard(
                'Discovery Insight',
                'Your most frequent choices are graded "$avgGrade". Try exploring more "A" rated items in your Top Restaurants to boost your score.',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnalyticsCard({
    required String title,
    required String value,
    required String subtitle,
    required Color valueColor,
    bool isGrade = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: valueColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: AppConstants.spacingS),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppColors.textHint, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: valueColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: valueColor, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontWeight: FontWeight.bold,
                fontSize: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradeDistribution(Map<String, int> distribution) {
    final grades = ['A', 'B', 'C', 'D', 'F'];
    final maxCount = distribution.values.isEmpty ? 1 : distribution.values.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: grades.map((grade) {
          final count = distribution[grade] ?? 0;
          final percent = count / maxCount;
          final color = _getGradeColor(grade);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingS),
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  child: Text(
                    grade,
                    style: TextStyle(fontWeight: FontWeight.bold, color: color),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: Stack(
                    children: [
                      Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: percent.clamp(0.05, 1.0),
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                color: color.withValues(alpha: 0.3),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                SizedBox(
                  width: 30,
                  child: Text(
                    count.toString(),
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHealthTrendsChart(List<dynamic> trends) {
    if (trends.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 200,
      padding: const EdgeInsets.only(right: AppConstants.spacingM, top: AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(color: AppColors.border),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: AppColors.border,
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < trends.length) {
                    final date = trends[index]['date'] as DateTime;
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        DateFormat('E').format(date).substring(0, 1),
                        style: const TextStyle(color: AppColors.textHint, fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  const map = {1: 'F', 2: 'D', 3: 'C', 4: 'B', 5: 'A'};
                  return Text(
                    map[value.toInt()] ?? '',
                    style: TextStyle(
                      color: _getGradeColor(map[value.toInt()] ?? ''),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (trends.length - 1).toDouble(),
          minY: 0,
          maxY: 5,
          lineBarsData: [
            LineChartBarData(
              spots: trends.asMap().entries.map((e) {
                return FlSpot(e.key.toDouble(), (e.value['score'] as int).toDouble());
              }).toList(),
              isCurved: true,
              gradient: const LinearGradient(colors: [AppColors.secondary, AppColors.primary]),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                  radius: 4,
                  color: AppColors.background,
                  strokeWidth: 2,
                  strokeColor: AppColors.primary,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.2),
                    AppColors.primary.withValues(alpha: 0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightCard(String title, String insight) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: const Color(0xFF6366F1).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline, color: Color(0xFF6366F1)),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6366F1),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXs),
                Text(
                  insight,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedMealsTab() {
    return BlocBuilder<DiscoveryCubit, DiscoveryState>(
      builder: (context, state) {
        if (state is DiscoveryLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final meals = state is DiscoveryLoaded ? state.meals : [];

        if (meals.isEmpty) {
          return _buildEmptyState(
            Icons.bookmark_border,
            'No saved meals yet',
            'Items you save during scanning will appear here for quick access.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          itemCount: meals.length,
          itemBuilder: (context, index) {
            final savedMeal = meals[index];
            final nutrition = savedMeal.nutritionInfo;

            return Dismissible(
              key: Key('meal-${savedMeal.id}'),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
                child: const Icon(Icons.delete_outline, color: AppColors.error),
              ),
              onDismissed: (_) {
                context.read<DiscoveryCubit>().removeMeal(savedMeal.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${savedMeal.name} removed from Vault')),
                );
              },
              child: _buildMealCard(savedMeal.name, nutrition),
            );
          },
        );
      },
    );
  }

  Widget _buildMealCard(String name, NutritionInfo nutrition) {
    final grade = nutrition.healthGrade ?? 'C';
    final gradeColor = _getGradeColor(grade);

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppConstants.spacingM),
        onTap: () {
          context.push(
            AppRoutes.menuItemDetail,
            extra: {
              'item': MenuItem(id: name, name: name),
              'nutrition': nutrition,
            },
          );
        },
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: gradeColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: gradeColor, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            grade,
            style: TextStyle(
              color: gradeColor,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          '${nutrition.calories.toInt()} kcal • ${nutrition.protein?.toInt() ?? 0}g protein',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textHint),
      ),
    );
  }

  Widget _buildSavedRestaurantsTab() {
    return BlocBuilder<DiscoveryCubit, DiscoveryState>(
      builder: (context, state) {
        final restaurants = state is DiscoveryLoaded ? state.restaurants : [];

        if (restaurants.isEmpty) {
          return _buildEmptyState(
            Icons.restaurant,
            'No saved restaurants',
            'Keep track of your favorite spots to eat healthy.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          itemCount: restaurants.length,
          itemBuilder: (context, index) {
            final restaurant = restaurants[index];
            return Dismissible(
              key: Key('restaurant-${restaurant.id}'),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
                child: const Icon(Icons.delete_outline, color: AppColors.error),
              ),
              onDismissed: (_) {
                context.read<DiscoveryCubit>().removeRestaurant(restaurant.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${restaurant.name} removed from Vault')),
                );
              },
              child: Card(
                margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(AppConstants.spacingM),
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.secondary,
                    child: Icon(Icons.store, color: Colors.white),
                  ),
                  title: Text(
                    restaurant.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(restaurant.address),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: AppColors.textHint.withValues(alpha: 0.5)),
            const SizedBox(height: AppConstants.spacingM),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.spacingS),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textHint),
            ),
          ],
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
}
