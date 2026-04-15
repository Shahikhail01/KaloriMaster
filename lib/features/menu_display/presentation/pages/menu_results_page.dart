import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../menu_scanner/domain/entities/menu.dart';
import '../../../menu_scanner/domain/entities/menu_item.dart';
import '../../../calorie_lookup/domain/entities/nutrition_info.dart';
import '../../../calorie_lookup/presentation/bloc/nutrition_cubit.dart';
import '../../../calorie_lookup/presentation/bloc/nutrition_state.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../widgets/menu_header.dart';
import '../widgets/menu_item_card.dart';

class MenuResultsPage extends StatefulWidget {
  final Menu menu;

  const MenuResultsPage({super.key, required this.menu});

  @override
  State<MenuResultsPage> createState() => _MenuResultsPageState();
}

class _MenuResultsPageState extends State<MenuResultsPage> {
  final TextEditingController _filterController = TextEditingController();
  Map<String, NutritionInfo> _cachedNutritionMap = const {};
  String _filterQuery = '';

  @override
  void initState() {
    super.initState();
    final names = widget.menu.items.map((i) => i.name).toList();
    context.read<NutritionCubit>().loadNutritionForItems(names);
    _filterController.addListener(() {
      setState(() {
        _filterQuery = _filterController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Menu Results'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.go(AppRoutes.home),
        ),
      ),
      body: Column(
        children: [
          MenuHeader(menu: widget.menu),
          _buildToolsBar(context),
          BlocBuilder<NutritionCubit, NutritionState>(
            builder: (context, nutritionState) {
              if (nutritionState is NutritionLoading) {
                return const Padding(
                  padding: EdgeInsets.all(AppConstants.spacingM),
                  child: LinearProgressIndicator(color: AppColors.primary),
                );
              }
              if (nutritionState is NutritionError) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.spacingM,
                    0,
                    AppConstants.spacingM,
                    AppConstants.spacingS,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppConstants.spacingM),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                      border: Border.all(
                          color: AppColors.warning.withValues(alpha: 0.27)),
                    ),
                    child: Text(
                      nutritionState.message,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          Expanded(
            child: widget.menu.items.isEmpty
                ? _emptyState()
                : BlocBuilder<NutritionCubit, NutritionState>(
                    builder: (context, nutritionState) {
                      if (nutritionState is NutritionLoaded) {
                        _cachedNutritionMap = nutritionState.nutritionMap;
                      }

                      final nutritionMap = nutritionState is NutritionLoaded
                          ? nutritionState.nutritionMap
                          : _cachedNutritionMap;

                      final visibleItems = _filterQuery.isEmpty
                          ? widget.menu.items
                          : widget.menu.items.where((item) {
                              final description = item.description ?? '';
                              return item.name
                                      .toLowerCase()
                                      .contains(_filterQuery) ||
                                  description
                                      .toLowerCase()
                                      .contains(_filterQuery);
                            }).toList();

                      if (visibleItems.isEmpty) {
                        return _filteredEmptyState();
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.only(
                            top: AppConstants.spacingS,
                            bottom: AppConstants.spacingXxl),
                        itemCount: visibleItems.length,
                        itemBuilder: (context, idx) {
                          final item = visibleItems[idx];
                          final nutrition =
                              nutritionMap[item.name.toLowerCase()];
                          final enrichedItem = nutrition != null
                              ? MenuItem(
                                  id: item.id,
                                  name: item.name,
                                  description: item.description,
                                  price: item.price,
                                  estimatedCalories: nutrition.calories.toInt(),
                                )
                              : item;

                          return MenuItemCard(
                            item: enrichedItem,
                            onTap: () => context.push(
                              AppRoutes.menuItemDetail,
                              extra: {
                                'item': enrichedItem,
                                'nutrition': nutrition,
                                'restaurantName': widget.menu.restaurantName,
                                'nutritionCubit':
                                    context.read<NutritionCubit>(),
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: AppColors.textHint),
          SizedBox(height: AppConstants.spacingM),
          Text(
            'No menu items detected',
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
          SizedBox(height: AppConstants.spacingS),
          Text(
            'Try scanning again with better lighting.',
            style: TextStyle(fontSize: 13, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }

  Widget _filteredEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.filter_alt_off, size: 52, color: AppColors.textHint),
          SizedBox(height: AppConstants.spacingM),
          Text(
            'No scanned items match this filter',
            style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildToolsBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spacingM,
        AppConstants.spacingS,
        AppConstants.spacingM,
        AppConstants.spacingS,
      ),
      child: LayoutBuilder(
        builder: (layoutContext, constraints) {
          final filterField = TextField(
            controller: _filterController,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Filter scanned items',
              hintStyle: const TextStyle(color: AppColors.textHint),
              prefixIcon: const Icon(Icons.search, color: AppColors.textHint),
              isDense: true,
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          );

          final manualLookupButton = ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 0, maxWidth: 160),
            child: FilledButton.icon(
              onPressed: () => _showManualLookupDialog(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                maximumSize: const Size(160, 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.tune),
              label: const Text('One Item'),
            ),
          );

          if (constraints.maxWidth < 420) {
            return SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  filterField,
                  const SizedBox(height: AppConstants.spacingS),
                  Align(
                    alignment: Alignment.centerRight,
                    child: manualLookupButton,
                  ),
                ],
              ),
            );
          }

          return SizedBox(
            width: double.infinity,
            child: Row(
              children: [
                Expanded(child: filterField),
                const SizedBox(width: AppConstants.spacingS),
                manualLookupButton,
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showManualLookupDialog(BuildContext context) async {
    final controller = TextEditingController();
    final itemName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceElevated,
          title: const Text('Look Up One Item',
              style: TextStyle(color: AppColors.textPrimary)),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Enter a dish name',
              hintStyle: const TextStyle(color: AppColors.textHint),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
            onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text('Look Up'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    final trimmedName = itemName?.trim();
    if (!context.mounted) return;
    if (trimmedName == null || trimmedName.isEmpty) return;

    context.read<NutritionCubit>().lookupSingle(trimmedName);
    context.push(
      AppRoutes.menuItemDetail,
      extra: {
        'item': MenuItem(
          id: 'manual-${DateTime.now().microsecondsSinceEpoch}',
          name: trimmedName,
        ),
        'nutrition': _cachedNutritionMap[trimmedName.toLowerCase()],
        'nutritionCubit': context.read<NutritionCubit>(),
      },
    );
  }
}
