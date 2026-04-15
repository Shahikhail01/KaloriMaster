import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_routes.dart';
import '../../features/splash/presentation/bloc/splash_cubit.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/permissions/presentation/bloc/permissions_cubit.dart';
import '../../features/permissions/presentation/pages/permissions_page.dart';
import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/auth/presentation/pages/auth_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/enhanced_home_page.dart';
import '../../features/menu_scanner/presentation/bloc/scanner_cubit.dart';
import '../../features/menu_scanner/presentation/pages/scanner_page.dart';
import '../../features/menu_scanner/domain/entities/menu.dart';
import '../../features/menu_scanner/domain/entities/menu_item.dart';
import '../../features/calorie_lookup/domain/entities/nutrition_info.dart';
import '../../features/calorie_lookup/presentation/bloc/nutrition_cubit.dart';
import '../../features/menu_display/presentation/bloc/menu_display_cubit.dart';
import '../../features/menu_display/presentation/pages/menu_results_page.dart';
import '../../features/menu_display/presentation/pages/menu_item_detail_page.dart';
import '../../features/user_profile/presentation/bloc/user_profile_cubit.dart';
import '../../features/user_profile/presentation/pages/user_profile_setup_page.dart';
import '../../features/scan_history/presentation/bloc/scan_history_cubit.dart';
import '../../features/scan_history/presentation/pages/scan_history_page.dart';
import '../../features/meal_log/presentation/bloc/meal_log_cubit.dart';
import '../../features/discovery/presentation/bloc/discovery_cubit.dart';
import '../../features/discovery/presentation/pages/the_vault_page.dart';
import '../../injection/injection.dart';

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<SplashCubit>(),
        child: const SplashPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.permissions,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<PermissionsCubit>(),
        child: const PermissionsPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.auth,
      builder: (context, state) => BlocProvider.value(
        value: sl<AuthCubit>(),
        child: const AuthPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => BlocProvider.value(
        value: sl<AuthCubit>(),
        child: const LoginPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => BlocProvider.value(
        value: sl<AuthCubit>(),
        child: const RegisterPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<MenuDisplayCubit>()),
          BlocProvider(create: (_) => sl<MealLogCubit>()),
          BlocProvider(create: (_) => sl<UserProfileCubit>()),
          BlocProvider(create: (_) => sl<DiscoveryCubit>()..loadDiscoveryHub()),
        ],
        child: const EnhancedHomePage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.enhancedHome,
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<MenuDisplayCubit>()),
          BlocProvider(create: (_) => sl<MealLogCubit>()),
          BlocProvider(create: (_) => sl<UserProfileCubit>()),
          BlocProvider(create: (_) => sl<DiscoveryCubit>()..loadDiscoveryHub()),
        ],
        child: const EnhancedHomePage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.profileSetup,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<UserProfileCubit>(),
        child: const UserProfileSetupPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.scanHistory,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<ScanHistoryCubit>(),
        child: const ScanHistoryPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.theVault,
      builder: (context, state) => BlocProvider.value(
        value: sl<DiscoveryCubit>(),
        child: const TheVaultPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.scanner,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<ScannerCubit>(),
        child: const ScannerPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.menuResults,
      builder: (context, state) {
        final menu = state.extra as Menu;
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => sl<NutritionCubit>()),
            BlocProvider.value(value: sl<DiscoveryCubit>()),
          ],
          child: MenuResultsPage(menu: menu),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.menuItemDetail,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        final nutritionCubit = extra['nutritionCubit'] as NutritionCubit?;

        final child = MultiBlocProvider(
          providers: [
            BlocProvider.value(value: sl<MealLogCubit>()),
            BlocProvider.value(value: sl<DiscoveryCubit>()),
          ],
          child: MenuItemDetailPage(
            item: extra['item'] as MenuItem,
            nutrition: extra['nutrition'] as NutritionInfo?,
            restaurantName: extra['restaurantName'] as String?,
          ),
        );

        if (nutritionCubit == null) {
          return child;
        }

        return BlocProvider.value(
          value: nutritionCubit,
          child: child,
        );
      },
    ),
  ],
);
