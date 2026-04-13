import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../menu_display/presentation/bloc/menu_display_cubit.dart';
import '../../../menu_display/presentation/bloc/menu_display_state.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<MenuDisplayCubit>().loadCachedMenus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('KaloriMaster'),
        ),
        body: BlocBuilder<MenuDisplayCubit, MenuDisplayState>(
          builder: (context, state) {
            if (state is MenuDisplayLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is MenuDisplayError) {
              return Center(
                child: Text(state.message,
                    style: const TextStyle(color: AppColors.error)),
              );
            }

            if (state is MenuDisplayLoaded && state.menus.isNotEmpty) {
              return ListView(
                padding: const EdgeInsets.only(bottom: 100),
                children: [
                  _sectionHeader('Recent Scans'),
                  ...state.menus.map((menu) {
                    return _menuTile(context, menu);
                  }),
                ],
              );
            }

            return _emptyState();
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(AppRoutes.scanner),
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.camera_alt, color: Colors.white),
          label: const Text('Scan Menu',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingL, vertical: AppConstants.spacingM),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _menuTile(BuildContext context, dynamic menu) {
    return Card(
      margin: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingM, vertical: AppConstants.spacingXs),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppConstants.spacingM),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(26),
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
          ),
          child: const Icon(Icons.restaurant_menu, color: AppColors.primary),
        ),
        title: Text(menu.restaurantName,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${menu.items.length} items'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.menuResults, extra: menu),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.restaurant_menu,
                size: 50, color: AppColors.primary),
          ),
          const SizedBox(height: AppConstants.spacingL),
          const Text(
            'No menus scanned yet',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppConstants.spacingS),
          const Text(
            'Tap the button below to scan\nyour first restaurant menu.',
            style: TextStyle(
                fontSize: 14, color: AppColors.textSecondary, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
