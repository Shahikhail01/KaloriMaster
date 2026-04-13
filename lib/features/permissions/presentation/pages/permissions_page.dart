import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/permissions_cubit.dart';
import '../bloc/permissions_state.dart';
import '../widgets/permission_card.dart';

class PermissionsPage extends StatefulWidget {
  const PermissionsPage({super.key});

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<PermissionsPage> {
  @override
  void initState() {
    super.initState();
    context.read<PermissionsCubit>().loadPermissions();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PermissionsCubit, PermissionsState>(
      listener: (context, state) {
        if (state is PermissionsAllGranted) {
          context.go(AppRoutes.auth);
        } else if (state is PermissionsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              action: SnackBarAction(
                label: 'Settings',
                textColor: Colors.white,
                onPressed: () => context.read<PermissionsCubit>().openSettings(),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppConstants.spacingXl),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(26),
                    borderRadius: BorderRadius.circular(AppConstants.radiusL),
                  ),
                  child: const Icon(Icons.security, color: AppColors.primary, size: 32),
                ),
                const SizedBox(height: AppConstants.spacingL),
                const Text(
                  'Permissions Needed',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingS),
                const Text(
                  'KaloriMaster needs the following permissions to scan and analyze menus for you.',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXl),
                BlocBuilder<PermissionsCubit, PermissionsState>(
                  builder: (context, state) {
                    if (state is PermissionsLoaded) {
                      return Column(
                        children: state.permissions
                            .map((p) => PermissionCard(permission: p))
                            .toList(),
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () =>
                      context.read<PermissionsCubit>().requestPermissions(),
                  child: const Text('Grant Permissions'),
                ),
                const SizedBox(height: AppConstants.spacingM),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
