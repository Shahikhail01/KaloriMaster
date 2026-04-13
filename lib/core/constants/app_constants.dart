class AppConstants {
  AppConstants._();

  // Cache
  static const int cacheDurationDays = 7;
  static const String menuCacheBox = 'menu_cache';
  static const String nutritionCacheBox = 'nutrition_cache';
  static const String userBox = 'user_box';

  // Spacing
  static const double spacingXs = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXl = 32.0;
  static const double spacingXxl = 48.0;

  // Border radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXl = 24.0;

  // Elevation
  static const double elevationCard = 2.0;
  static const double elevationButton = 4.0;
  static const double elevationDialog = 8.0;

  // Touch targets
  static const double minTouchTarget = 48.0;

  // Animation durations
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 600);
  static const Duration splashDuration = Duration(seconds: 2);
}
