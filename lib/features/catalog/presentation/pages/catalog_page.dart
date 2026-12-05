import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/presentation/widgets/sf_page_header.dart';
import '../../../../core/presentation/widgets/sf_tactile_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/value_objects/catalog_value_objects.dart';
import '../controllers/catalog_controller.dart';
import '../providers/catalog_providers.dart';

/// Main buyer vehicle catalog screen with search, brand/condition filters,
/// and a floating side-by-side comparison tray.
class CatalogPage extends ConsumerStatefulWidget {
  const CatalogPage({super.key});

  @override
  ConsumerState<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends ConsumerState<CatalogPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(catalogControllerProvider.notifier).loadInitial(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleCompare(String vehicleId) {
    final error = ref
        .read(catalogControllerProvider.notifier)
        .toggleComparison(vehicleId);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(catalogControllerProvider);
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(catalogControllerProvider.notifier).loadInitial(),
        child: Column(
          children: [
            SfPageHeader(
              badgeLabel: 'BUYER PORTAL',
              title: 'Vehicle Catalog',
              subtitle: 'Explore verified vehicles and compare financing options',
              actions: [
                if (state.comparisonIds.length >= 2)
                  FilledButton.tonalIcon(
                    key: const ValueKey('open_compare_button'),
                    onPressed: () => context.push('/catalog/compare'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white.withAlpha(32),
                      foregroundColor: AppColors.surface0,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      minimumSize: const Size(0, 36),
                    ),
                    icon: const Icon(Icons.compare_arrows_rounded, size: 17),
                    label: Text('Compare (${state.comparisonIds.length})'),
                  ),
              ],
            ),
            _CatalogFiltersBar(
              searchController: _searchController,
              state: state,
              onSearchSubmitted: (query) =>
                  ref.read(catalogControllerProvider.notifier).applyFilters(
                        searchModel: query,
                      ),
              onBrandSelected: (brand) =>
                  ref.read(catalogControllerProvider.notifier).applyFilters(
                        brand: brand,
                        clearBrand: brand == null,
                      ),
              onConditionSelected: (condition) =>
                  ref.read(catalogControllerProvider.notifier).applyFilters(
                        condition: condition,
                        clearCondition: condition == null,
                      ),
            ),
            Expanded(
              child: _buildBody(context, state, colors),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    CatalogState state,
    SmartFinanceColors colors,
  ) {
    if (state.isLoading && state.vehicles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null && state.vehicles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, size: 48, color: colors.danger),
              const SizedBox(height: 12),
              Text(
                state.errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    ref.read(catalogControllerProvider.notifier).loadInitial(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state.vehicles.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No vehicles match the selected filters.'),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 104),
      itemCount: state.vehicles.length + (state.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.vehicles.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: state.isLoadingMore
                  ? const CircularProgressIndicator()
                  : OutlinedButton(
                      onPressed: () => ref
                          .read(catalogControllerProvider.notifier)
                          .loadNextPage(),
                      child: const Text('Load more vehicles'),
                    ),
            ),
          );
        }

        final vehicle = state.vehicles[index];
        final isSelected = state.comparisonIds.contains(vehicle.id);
        return _VehicleCard(
          vehicle: vehicle,
          isSelectedForComparison: isSelected,
          onTap: () => context.push('/catalog/${vehicle.id}'),
          onToggleCompare: () => _toggleCompare(vehicle.id),
        );
      },
    );
  }
}

class _CatalogFiltersBar extends StatelessWidget {
  const _CatalogFiltersBar({
    required this.searchController,
    required this.state,
    required this.onSearchSubmitted,
    required this.onBrandSelected,
    required this.onConditionSelected,
  });

  final TextEditingController searchController;
  final CatalogState state;
  final ValueChanged<String> onSearchSubmitted;
  final ValueChanged<String?> onBrandSelected;
  final ValueChanged<VehicleCondition?> onConditionSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface0,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        children: [
          TextField(
            key: const ValueKey('catalog_search_field'),
            controller: searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: onSearchSubmitted,
            decoration: InputDecoration(
              hintText: 'Search model (e.g. Corolla, CX-5)...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward_rounded),
                onPressed: () => onSearchSubmitted(searchController.text),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FilterPill(
                  label: 'All Brands',
                  selected: state.selectedBrand == null,
                  onTap: () => onBrandSelected(null),
                ),
                for (final brand in state.brands)
                  _FilterPill(
                    label: brand,
                    selected: state.selectedBrand == brand,
                    onTap: () => onBrandSelected(brand),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _FilterPill(
                label: 'All',
                selected: state.selectedCondition == null,
                onTap: () => onConditionSelected(null),
              ),
              _FilterPill(
                label: 'New',
                selected: state.selectedCondition == VehicleCondition.newVehicle,
                onTap: () => onConditionSelected(VehicleCondition.newVehicle),
              ),
              _FilterPill(
                label: 'Used',
                selected: state.selectedCondition == VehicleCondition.used,
                onTap: () => onConditionSelected(VehicleCondition.used),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? AppColors.brandPrimary : AppColors.surface100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.brandPrimary : AppColors.surface200,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.surface0 : AppColors.brandNavy,
            ),
          ),
        ),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.vehicle,
    required this.isSelectedForComparison,
    required this.onTap,
    required this.onToggleCompare,
  });

  final Vehicle vehicle;
  final bool isSelectedForComparison;
  final VoidCallback onTap;
  final VoidCallback onToggleCompare;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;
    final priceFormatted = NumberFormat.currency(
      symbol: '${vehicle.currency} ',
      decimalDigits: 0,
    ).format(vehicle.priceAmount);

    final primaryImage = vehicle.images.isNotEmpty
        ? vehicle.images.first
        : vehicle.imagePath;

    return SfTactileCard(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.only(bottom: 14),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: 'vehicle_image_${vehicle.id}',
              child: Container(
                height: 164,
                color: AppColors.primary50,
                child: primaryImage != null && primaryImage.startsWith('http')
                    ? Image.network(
                        primaryImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => const Center(
                          child: Icon(
                            Icons.directions_car_filled_rounded,
                            size: 56,
                            color: AppColors.primary400,
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.directions_car_filled_rounded,
                          size: 56,
                          color: AppColors.primary400,
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          vehicle.displayName,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandNavy,
                          ),
                        ),
                      ),
                      if (vehicle.inspectionVerified)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.successSurface,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: colors.success,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Verified',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: colors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    priceFormatted,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _SpecChip(
                        icon: Icons.speed_rounded,
                        label: vehicle.mileage != null
                            ? '${vehicle.mileage} km'
                            : '0 km',
                      ),
                      if (vehicle.transmission != null)
                        _SpecChip(
                          icon: Icons.settings_outlined,
                          label: vehicle.transmission!,
                        ),
                      const Spacer(),
                      OutlinedButton.icon(
                        key: ValueKey('compare_toggle_${vehicle.id}'),
                        onPressed: onToggleCompare,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          backgroundColor: isSelectedForComparison
                              ? AppColors.primary50
                              : null,
                          side: BorderSide(
                            color: isSelectedForComparison
                                ? AppColors.brandPrimary
                                : AppColors.surface200,
                          ),
                        ),
                        icon: Icon(
                          isSelectedForComparison
                              ? Icons.check_rounded
                              : Icons.compare_arrows_rounded,
                          size: 16,
                        ),
                        label: Text(
                          isSelectedForComparison ? 'Added' : 'Compare',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.surface700),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.surface700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
