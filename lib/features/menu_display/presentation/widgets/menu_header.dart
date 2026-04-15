import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../menu_scanner/domain/entities/menu.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../features/discovery/presentation/bloc/discovery_cubit.dart';
import '../../../../features/discovery/domain/entities/saved_restaurant.dart';

class MenuHeader extends StatelessWidget {
  final Menu menu;

  const MenuHeader({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiscoveryCubit, DiscoveryState>(
      builder: (context, state) {
        final isSaved = state is DiscoveryLoaded &&
            state.restaurants.any((r) => r.name == menu.restaurantName);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppConstants.spacingL),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(26),
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                    ),
                    child: const Icon(Icons.restaurant_menu,
                        color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: AppConstants.spacingM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          menu.restaurantName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${menu.items.length} items scanned',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: isSaved ? AppColors.primary : AppColors.textHint,
                    ),
                    onPressed: () {
                      if (isSaved) {
                        final restaurantId = (state as DiscoveryLoaded).restaurants
                            .firstWhere((r) => r.name == menu.restaurantName)
                            .id;
                        context.read<DiscoveryCubit>().removeRestaurant(restaurantId);
                      } else {
                        final restaurant = SavedRestaurant(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          name: menu.restaurantName,
                          address: 'Captured via Scan',
                          savedAt: DateTime.now(),
                        );
                        context.read<DiscoveryCubit>().saveNewRestaurant(restaurant);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacingS),
              Text(
                _formatDate(menu.scannedAt),
                style: const TextStyle(fontSize: 12, color: AppColors.textHint),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} at ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
