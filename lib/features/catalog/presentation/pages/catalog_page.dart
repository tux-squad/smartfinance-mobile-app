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

/// Minimalist buyer vehicle catalog with search, modal filter sheet,
/// and side-by-side comparison tray.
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

  Future<void> _openFilterSheet(CatalogState state) async {
    var tempBrand = state.selectedBrand;
    var tempCondition = state.selectedCondition;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Vehicles',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandNavy,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              tempBrand = null;
                              tempCondition = null;
                            });
                          },
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Condition',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.surface700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<VehicleCondition?>(
                      segments: const [
                        ButtonSegment(value: null, label: Text('All')),
                        ButtonSegment(
                          value: VehicleCondition.newVehicle,
                          label: Text('New'),
                        ),
                        ButtonSegment(
                          value: VehicleCondition.used,
                          label: Text('Used'),
                        ),
                      ],
                      selected: {tempCondition},
                      onSelectionChanged: (selection) =>
                          setModalState(() => tempCondition = selection.first),
                    ),
                    if (state.brands.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Brand',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.surface700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('All Brands'),
                            selected: tempBrand == null,
                            onSelected: (_) =>
                                setModalState(() => tempBrand = null),
                          ),
                          for (final brand in state.brands)
                            ChoiceChip(
                              label: Text(brand),
                              selected: tempBrand == brand,
                              onSelected: (_) =>
                                  setModalState(() => tempBrand = brand),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      key: const ValueKey('apply_filters_button'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        ref
                            .read(catalogControllerProvider.notifier)
                            .applyFilters(
                              brand: tempBrand,
                              clearBrand: tempBrand == null,
                              condition: tempCondition,
                              clearCondition: tempCondition == null,
                            );
                      },
                      child: const Text('Apply Filters'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(catalogControllerProvider);
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;

    final hasActiveFilter =
        state.selectedBrand != null || state.selectedCondition != null;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(catalogControllerProvider.notifier).loadInitial(),
        child: Column(
          children: [
            SfPageHeader(
              title: 'Vehicle Catalog',
              subtitle: 'Verified inventory & financing options',
              actions: [
                if (state.comparisonIds.length >= 2)
                  FilledButton.tonalIcon(
                    key: const ValueKey('open_compare_button'),
                    onPressed: () => context.push('/catalog/compare'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      foregroundColor: AppColors.surface0,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      minimumSize: const Size(0, 36),
                    ),
                    icon: const Icon(Icons.compare_arrows_rounded, size: 17),
                    label: Text('Compare (${state.comparisonIds.length})'),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('catalog_search_field'),
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (query) => ref
                          .read(catalogControllerProvider.notifier)
                          .applyFilters(searchModel: query),
                      decoration: InputDecoration(
                        hintText: 'Search model (e.g. Corolla, CX-5)...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: AppColors.surface200),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    key: const ValueKey('catalog_filter_button'),
                    onPressed: () => _openFilterSheet(state),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: hasActiveFilter
                          ? AppColors.brandPrimary
                          : AppColors.surface0,
                      foregroundColor: hasActiveFilter
                          ? AppColors.surface0
                          : AppColors.brandNavy,
                      side: BorderSide(
                        color: hasActiveFilter
                            ? AppColors.brandPrimary
                            : AppColors.surface200,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.tune_rounded, size: 20),
                  ),
                ],
              ),
            ),
            if (hasActiveFilter)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                child: Row(
                  children: [
                    if (state.selectedBrand != null)
                      _ActiveFilterTag(
                        label: state.selectedBrand!,
                        onRemove: () => ref
                            .read(catalogControllerProvider.notifier)
                            .applyFilters(clearBrand: true),
                      ),
                    if (state.selectedCondition != null)
                      _ActiveFilterTag(
                        label: state.selectedCondition!.apiValue,
                        onRemove: () => ref
                            .read(catalogControllerProvider.notifier)
                            .applyFilters(clearCondition: true),
                      ),
                  ],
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
              Text(state.errorMessage!, textAlign: TextAlign.center),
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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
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
        return _MinimalistVehicleCard(
          vehicle: vehicle,
          isSelectedForComparison: isSelected,
          onTap: () => context.push('/catalog/${vehicle.id}'),
          onToggleCompare: () => _toggleCompare(vehicle.id),
          onSimulate: () => context.go('/simulator?vehicleId=${vehicle.id}'),
        );
      },
    );
  }
}

class _ActiveFilterTag extends StatelessWidget {
  const _ActiveFilterTag({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.brandPrimary,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close_rounded,
              size: 14,
              color: AppColors.brandPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MinimalistVehicleCard extends StatelessWidget {
  const _MinimalistVehicleCard({
    required this.vehicle,
    required this.isSelectedForComparison,
    required this.onTap,
    required this.onToggleCompare,
    required this.onSimulate,
  });

  final Vehicle vehicle;
  final bool isSelectedForComparison;
  final VoidCallback onTap;
  final VoidCallback onToggleCompare;
  final VoidCallback onSimulate;

  int _estimateMonthlyInstallment() {
    final financed = vehicle.priceAmount * 0.8;
    const monthlyRate = 0.095 / 12;
    const months = 48;
    var factor = 1.0;
    for (var i = 0; i < months; i++) {
      factor *= 1 + monthlyRate;
    }
    return (financed * (monthlyRate * factor) / (factor - 1)).round();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;
    final priceFormatted = NumberFormat.currency(
      symbol: '${vehicle.currency} ',
      decimalDigits: 0,
    ).format(vehicle.priceAmount);
    final monthlyEstimate = NumberFormat.decimalPattern().format(
      _estimateMonthlyInstallment(),
    );
    final symbol = vehicle.currency == 'PEN' ? 'S/' : r'$';

    final primaryImage = vehicle.images.isNotEmpty
        ? vehicle.images.first
        : vehicle.imagePath;

    final isNew = vehicle.condition == VehicleCondition.newVehicle;

    return SfTactileCard(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.surface200),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'vehicle_image_${vehicle.id}',
                  child: Container(
                    height: 184,
                    width: double.infinity,
                    color: AppColors.surface100,
                    child:
                        primaryImage != null && primaryImage.startsWith('http')
                            ? Image.network(
                                primaryImage,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stack) =>
                                    const Center(
                                  child: Icon(
                                    Icons.directions_car_filled_rounded,
                                    size: 54,
                                    color: AppColors.surface200,
                                  ),
                                ),
                              )
                            : const Center(
                                child: Icon(
                                  Icons.directions_car_filled_rounded,
                                  size: 54,
                                  color: AppColors.surface200,
                                ),
                              ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          AppColors.surface950.withAlpha(210),
                          Colors.transparent,
                          Colors.black.withAlpha(45),
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  top: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isNew ? colors.success : colors.warning,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              vehicle.condition.apiValue,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.surface0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(140),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${vehicle.manufactureYear}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.surface0,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandNavy.withAlpha(220),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withAlpha(40),
                          ),
                        ),
                        child: Text(
                          '~$symbol$monthlyEstimate/mo',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary200,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'CASH PRICE',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        priceFormatted,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.surface0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${vehicle.brand} ${vehicle.model}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandNavy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        vehicle.inspectionVerified
                            ? Icons.check_circle_rounded
                            : Icons.directions_car_outlined,
                        size: 14,
                        color: vehicle.inspectionVerified
                            ? colors.success
                            : AppColors.surface700,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        vehicle.inspectionVerified
                            ? 'Verified · ${vehicle.mileage ?? 0} km'
                            : '${vehicle.mileage ?? 0} km · ${vehicle.transmission ?? 'Automatic'}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: ValueKey('compare_toggle_${vehicle.id}'),
                          onPressed: onToggleCompare,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            foregroundColor: isSelectedForComparison
                                ? colors.success
                                : AppColors.brandNavy,
                            side: BorderSide(
                              color: isSelectedForComparison
                                  ? colors.success
                                  : AppColors.surface200,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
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
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onSimulate,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.calculate_outlined, size: 16),
                          label: const Text(
                            'Simulate',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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
