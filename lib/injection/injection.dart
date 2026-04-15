import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart' as g_sign_in;
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/api_constants.dart';
import '../core/constants/auth_constants.dart';
import '../core/services/permissions_service.dart';
import '../core/services/shared_prefs_service.dart';
import '../core/utils/network_info.dart';

import '../features/auth/data/datasources/firebase_auth_datasource.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/bloc/auth_cubit.dart';

import '../features/menu_scanner/data/datasources/menu_local_datasource.dart';
import '../features/menu_scanner/data/datasources/menu_remote_datasource.dart';
import '../features/menu_scanner/data/repositories/menu_repository_impl.dart';
import '../features/menu_scanner/domain/repositories/menu_repository.dart';
import '../features/menu_scanner/domain/usecases/scan_menu_usecase.dart';
import '../features/menu_scanner/presentation/bloc/scanner_cubit.dart';

import '../features/calorie_lookup/data/datasources/nutrition_local_datasource.dart';
import '../features/calorie_lookup/data/datasources/nutrition_remote_datasource.dart';
import '../features/calorie_lookup/data/repositories/nutrition_repository_impl.dart';
import '../features/calorie_lookup/domain/repositories/nutrition_repository.dart';
import '../features/calorie_lookup/domain/usecases/get_nutrition_info_usecase.dart';
import '../features/calorie_lookup/presentation/bloc/nutrition_cubit.dart';

import '../features/menu_display/presentation/bloc/menu_display_cubit.dart';
import '../features/permissions/presentation/bloc/permissions_cubit.dart';
import '../features/splash/presentation/bloc/splash_cubit.dart';

import '../features/user_profile/data/repositories/user_profile_repository_impl.dart';
import '../features/user_profile/domain/repositories/user_profile_repository.dart';
import '../features/user_profile/domain/usecases/user_profile_usecases.dart';
import '../features/user_profile/presentation/bloc/user_profile_cubit.dart';

import '../features/scan_history/data/repositories/scan_history_repository_impl.dart';
import '../features/scan_history/domain/repositories/scan_history_repository.dart';
import '../features/scan_history/presentation/bloc/scan_history_cubit.dart';

import '../features/meal_log/data/repositories/meal_log_repository_impl.dart';
import '../features/meal_log/domain/repositories/meal_log_repository.dart';
import '../features/meal_log/presentation/bloc/meal_log_cubit.dart';

import '../features/discovery/domain/services/health_grading_service.dart';
import '../features/discovery/data/datasources/discovery_local_datasource.dart';
import '../features/discovery/data/repositories/discovery_repository_impl.dart';
import '../features/discovery/domain/repositories/discovery_repository.dart';
import '../features/discovery/domain/usecases/discovery_usecases.dart';
import '../features/discovery/presentation/bloc/discovery_cubit.dart';


final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // External
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);

  // Google Sign In 7.2.0+ uses a singleton and needs initialization
  final googleSignIn = g_sign_in.GoogleSignIn.instance;
  await googleSignIn.initialize(
    clientId: AuthConstants.googleWebClientId,
  );
  sl.registerLazySingleton<g_sign_in.GoogleSignIn>(() => googleSignIn);
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<Dio>(() {
    final dio = Dio(BaseOptions(
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
    ));
    return dio;
  });

  // Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton<SharedPrefsService>(() => SharedPrefsService(sl()));
  sl.registerLazySingleton<PermissionsService>(() => PermissionsService());

  // Auth
  sl.registerLazySingleton<FirebaseAuthDataSource>(
    () => FirebaseAuthDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl()),
  );
  sl.registerFactory(() => AuthCubit(sl(), sl()));

  // Menu Scanner
  sl.registerLazySingleton<MenuRemoteDataSource>(
    () => MenuRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<MenuLocalDataSource>(
    () => MenuLocalDataSourceImpl(Hive),
  );
  sl.registerLazySingleton<MenuRepository>(
    () => MenuRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton(() => ScanMenuUseCase(sl()));
  sl.registerFactory(() => ScannerCubit(sl()));

  // Calorie Lookup
  sl.registerLazySingleton<HealthGradingService>(() => HealthGradingService());
  sl.registerLazySingleton<NutritionRemoteDataSource>(
    () => NutritionRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<NutritionLocalDataSource>(
    () => NutritionLocalDataSourceImpl(Hive),
  );
  sl.registerLazySingleton<NutritionRepository>(
    () => NutritionRepositoryImpl(sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerLazySingleton(() => GetNutritionInfoUseCase(sl()));
  sl.registerLazySingleton(() => GetNutritionBatchUseCase(sl()));
  sl.registerFactory(() => NutritionCubit(sl(), sl()));

  // Menu Display
  sl.registerFactory(() => MenuDisplayCubit(sl()));

  // Permissions
  sl.registerFactory(() => PermissionsCubit(sl(), sl()));

  // Splash
  sl.registerFactory(() => SplashCubit());

  // User Profile
  sl.registerLazySingleton<UserProfileLocalDataSource>(
    () => UserProfileLocalDataSourceImpl(Hive),
  );
  sl.registerLazySingleton<UserProfileRepository>(
    () => UserProfileRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetUserProfileUseCase(sl()));
  sl.registerLazySingleton(() => SaveUserProfileUseCase(sl()));
  sl.registerLazySingleton(() => IsProfileCompleteUseCase(sl()));
  sl.registerFactory(() => UserProfileCubit(
        getUserProfile: sl(),
        saveUserProfile: sl(),
        isProfileComplete: sl(),
      ));

  // Meal Log
  sl.registerLazySingleton<MealLogLocalDataSource>(
    () => MealLogLocalDataSourceImpl(Hive),
  );
  sl.registerLazySingleton<MealLogRepository>(
    () => MealLogRepositoryImpl(localDataSource: sl()),
  );
  sl.registerFactory(() => MealLogCubit(repository: sl()));

  // Scan History
  sl.registerLazySingleton<ScanHistoryLocalDataSource>(
    () => ScanHistoryLocalDataSourceImpl(Hive),
  );
  sl.registerLazySingleton<ScanHistoryRepository>(
    () => ScanHistoryRepositoryImpl(localDataSource: sl()),
  );
  sl.registerFactory(() => ScanHistoryCubit(repository: sl()));

  // Discovery
  sl.registerLazySingleton<DiscoveryLocalDataSource>(
    () => DiscoveryLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<DiscoveryRepository>(
    () => DiscoveryRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetSavedMealsUseCase(sl()));
  sl.registerLazySingleton(() => GetSavedRestaurantsUseCase(sl()));
  sl.registerLazySingleton(() => SaveMealUseCase(sl()));
  sl.registerLazySingleton(() => SaveRestaurantUseCase(sl()));
  sl.registerLazySingleton(() => DeleteMealUseCase(sl()));
  sl.registerLazySingleton(() => DeleteRestaurantUseCase(sl()));

  sl.registerFactory(() => DiscoveryCubit(
        getSavedMeals: sl(),
        getSavedRestaurants: sl(),
        saveMeal: sl(),
        saveRestaurant: sl(),
        deleteMeal: sl(),
        deleteRestaurant: sl(),
        scanHistoryRepository: sl(),
        mealLogRepository: sl(),
      ));
}

/// Auth-free version for web/testing — skips Firebase entirely.
Future<void> configureDependenciesForTesting() async {
  // External
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<Dio>(() {
    final dio = Dio(BaseOptions(
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
    ));
    return dio;
  });

  // Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton<SharedPrefsService>(() => SharedPrefsService(sl()));
  sl.registerLazySingleton<PermissionsService>(() => PermissionsService());

  // Menu Scanner
  sl.registerLazySingleton<MenuRemoteDataSource>(
    () => MenuRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<MenuLocalDataSource>(
    () => MenuLocalDataSourceImpl(Hive),
  );
  sl.registerLazySingleton<MenuRepository>(
    () => MenuRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton(() => ScanMenuUseCase(sl()));
  sl.registerFactory(() => ScannerCubit(sl()));

  // Calorie Lookup
  sl.registerLazySingleton<HealthGradingService>(() => HealthGradingService());
  sl.registerLazySingleton<NutritionRemoteDataSource>(
    () => NutritionRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<NutritionLocalDataSource>(
    () => NutritionLocalDataSourceImpl(Hive),
  );
  sl.registerLazySingleton<NutritionRepository>(
    () => NutritionRepositoryImpl(sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerLazySingleton(() => GetNutritionInfoUseCase(sl()));
  sl.registerLazySingleton(() => GetNutritionBatchUseCase(sl()));
  sl.registerFactory(() => NutritionCubit(sl(), sl()));

  // Menu Display
  sl.registerFactory(() => MenuDisplayCubit(sl()));

  // Permissions
  sl.registerFactory(() => PermissionsCubit(sl(), sl()));

  // Splash
  sl.registerFactory(() => SplashCubit());

  // User Profile
  sl.registerLazySingleton<UserProfileLocalDataSource>(
    () => UserProfileLocalDataSourceImpl(Hive),
  );
  sl.registerLazySingleton<UserProfileRepository>(
    () => UserProfileRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetUserProfileUseCase(sl()));
  sl.registerLazySingleton(() => SaveUserProfileUseCase(sl()));
  sl.registerLazySingleton(() => IsProfileCompleteUseCase(sl()));
  sl.registerFactory(() => UserProfileCubit(
        getUserProfile: sl(),
        saveUserProfile: sl(),
        isProfileComplete: sl(),
      ));

  // Meal Log
  sl.registerLazySingleton<MealLogLocalDataSource>(
    () => MealLogLocalDataSourceImpl(Hive),
  );
  sl.registerLazySingleton<MealLogRepository>(
    () => MealLogRepositoryImpl(localDataSource: sl()),
  );
  sl.registerFactory(() => MealLogCubit(repository: sl()));

  // Scan History
  sl.registerLazySingleton<ScanHistoryLocalDataSource>(
    () => ScanHistoryLocalDataSourceImpl(Hive),
  );
  sl.registerLazySingleton<ScanHistoryRepository>(
    () => ScanHistoryRepositoryImpl(localDataSource: sl()),
  );
  sl.registerFactory(() => ScanHistoryCubit(repository: sl()));

  // Discovery
  sl.registerLazySingleton<DiscoveryLocalDataSource>(
    () => DiscoveryLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<DiscoveryRepository>(
    () => DiscoveryRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetSavedMealsUseCase(sl()));
  sl.registerLazySingleton(() => GetSavedRestaurantsUseCase(sl()));
  sl.registerLazySingleton(() => SaveMealUseCase(sl()));
  sl.registerLazySingleton(() => SaveRestaurantUseCase(sl()));
  sl.registerLazySingleton(() => DeleteMealUseCase(sl()));
  sl.registerLazySingleton(() => DeleteRestaurantUseCase(sl()));

  sl.registerFactory(() => DiscoveryCubit(
        getSavedMeals: sl(),
        getSavedRestaurants: sl(),
        saveMeal: sl(),
        saveRestaurant: sl(),
        deleteMeal: sl(),
        deleteRestaurant: sl(),
        scanHistoryRepository: sl(),
        mealLogRepository: sl(),
      ));
}
