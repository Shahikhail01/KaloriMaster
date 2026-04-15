import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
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
                onPressed: () =>
                    context.read<PermissionsCubit>().openSettings(),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppConstants.spacingXl),
                  // Glowing security icon
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow:
                          AppColors.primaryGlow(radius: 24, opacity: 0.4),
                    ),
                    child: const Icon(Icons.security_rounded,
                        color: AppColors.onPrimary, size: 36),
                  ),
                  const SizedBox(height: AppConstants.spacingL),
                  ShaderMask(
                    shaderCallback: (b) =>
                        AppColors.primaryGradient.createShader(b),
                    child: Text(
                      'Permissions\nNeeded',
                      style: GoogleFonts.poppins(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingS),
                  Text(
                    'KaloriMaster needs the following permissions to scan and analyse menus for you.',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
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
                      return const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primary));
                    },
                  ),
                  const Spacer(),
                  // Gradient Grant button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow:
                            AppColors.primaryGlow(radius: 20, opacity: 0.4),
                      ),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () => context
                            .read<PermissionsCubit>()
                            .requestPermissions(),
                        child: Text(
                          'Grant Permissions',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
