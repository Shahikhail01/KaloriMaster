import 'package:flutter/material.dart';
import '../../domain/entities/nutrition_info.dart';

/// Displays a nutrition health score badge (1-10, color-coded)
class HealthScoreBadge extends StatelessWidget {
  final NutritionInfo nutrition;
  final double size;

  const HealthScoreBadge({
    super.key,
    required this.nutrition,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    final score = nutrition.calculateHealthScore();
    final color = _parseHexColor(nutrition.getHealthScoreColor());

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withAlpha(26), // 0.1 * 255
        border: Border.all(color: color, width: 3),
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // Added
        children: [
          Text(
            '$score',
            style: TextStyle(
              fontSize: size / 3, // Reduced
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          FittedBox( // Added
            child: Text(
              'Health Score',
              style: TextStyle(
                fontSize: size / 8,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _parseHexColor(String hexColor) {
    hexColor = hexColor.replaceAll('#', '');
    return Color(int.parse('FF$hexColor', radix: 16));
  }
}
