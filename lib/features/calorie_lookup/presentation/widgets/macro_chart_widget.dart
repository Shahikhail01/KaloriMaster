import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/nutrition_info.dart';
import '../../../../core/theme/app_colors.dart';

/// Displays nutrition macros as a pie/donut chart with percentages
class MacroChart extends StatelessWidget {
  final NutritionInfo nutrition;
  final double size;

  const MacroChart({super.key, 
    required this.nutrition,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    final macroPercentages = nutrition.getMacroPercentages();

    if (macroPercentages == null) {
      return SizedBox(
        height: size,
        child: Center(
          child: Text(
            'Incomplete macro data',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      );
    }

    final proteinPct = macroPercentages['protein'] ?? 0;
    final carbsPct = macroPercentages['carbs'] ?? 0;
    final fatPct = macroPercentages['fat'] ?? 0;

    return Column(
      children: [
        SizedBox(
          height: size,
          width: size,
          child: PieChart(
            PieChartData(
              sections: [
                PieChartSectionData(
                  color: AppColors.proteinColor,
                  value: proteinPct,
                  title:
                      '${proteinPct.toStringAsFixed(0)}%\nProtein',
                  radius: size / 3.5,
                  titleStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                PieChartSectionData(
                  color: AppColors.carbsColor,
                  value: carbsPct,
                  title:
                      '${carbsPct.toStringAsFixed(0)}%\nCarbs',
                  radius: size / 3.5,
                  titleStyle: const TextStyle(
                    color: AppColors.onPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                PieChartSectionData(
                  color: AppColors.fatColor,
                  value: fatPct,
                  title: '${fatPct.toStringAsFixed(0)}%\nFat',
                  radius: size / 3.5,
                  titleStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              centerSpaceRadius: size / 5,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            _MacroLegendItem(
              color: AppColors.proteinColor,
              label: 'Protein ${nutrition.protein?.toStringAsFixed(1)}g',
            ),
            _MacroLegendItem(
              color: AppColors.carbsColor,
              label: 'Carbs ${nutrition.carbs?.toStringAsFixed(1)}g',
            ),
            _MacroLegendItem(
              color: AppColors.fatColor,
              label: 'Fat ${nutrition.fat?.toStringAsFixed(1)}g',
            ),
          ],
        ),
      ],
    );
  }
}

class _MacroLegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _MacroLegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(backgroundColor: color),
      label: Text(label),
      backgroundColor: AppColors.surfaceVariant,
      side: BorderSide(color: color.withValues(alpha: 0.3)),
    );
  }
}
