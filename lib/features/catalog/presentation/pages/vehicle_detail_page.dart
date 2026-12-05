import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/presentation/widgets/sf_page_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../projections/domain/entities/depreciation_entities.dart';
import '../../domain/entities/vehicle.dart';
import '../controllers/catalog_controller.dart';

/// Vehicle detail page displaying specifications and 3-year depreciation summary.
class VehicleDetailPage extends ConsumerWidget {
  const VehicleDetailPage({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDetail = ref.watch(vehicleDetailProvider(vehicleId));
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;

    return Scaffold(
      body: Column(
        children: [
          const SfPageHeader(
            title: 'Vehicle Details',
            subtitle: 'Specifications & 3-year depreciation forecast',
            showBackButton: true,
          ),
          Expanded(
            child: asyncDetail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded, size: 48, color: colors.danger),
                const SizedBox(height: 12),
                Text(err.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () =>
                      ref.invalidate(vehicleDetailProvider(vehicleId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (data) => _DetailBody(
          vehicle: data.vehicle,
          depreciation: data.depreciation,
        ),
      ),
          ),
        ],
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.vehicle, required this.depreciation});

  final Vehicle vehicle;
  final VehicleDepreciationSummary? depreciation;

  @override
  Widget build(BuildContext context) {
    final priceFormatted = NumberFormat.currency(
      symbol: '${vehicle.currency} ',
      decimalDigits: 0,
    ).format(vehicle.priceAmount);

    final primaryImage = vehicle.images.isNotEmpty
        ? vehicle.images.first
        : vehicle.imagePath;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Hero(
            tag: 'vehicle_image_${vehicle.id}',
            child: Container(
              height: 220,
              color: AppColors.primary50,
              child: primaryImage != null && primaryImage.startsWith('http')
                  ? Image.network(
                      primaryImage,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => const Center(
                        child: Icon(
                          Icons.directions_car_filled_rounded,
                          size: 72,
                          color: AppColors.primary400,
                        ),
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.directions_car_filled_rounded,
                        size: 72,
                        color: AppColors.primary400,
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  vehicle.displayName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandNavy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  priceFormatted,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Specifications',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandNavy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _SpecRow('Condition', vehicle.condition.apiValue),
                        _SpecRow(
                          'Mileage',
                          vehicle.mileage != null ? '${vehicle.mileage} km' : '-',
                        ),
                        _SpecRow('Transmission', vehicle.transmission ?? '-'),
                        _SpecRow('Engine', vehicle.engine ?? '-'),
                        _SpecRow('Traction', vehicle.traction ?? '-'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (depreciation != null)
                  _DepreciationCard(depreciation: depreciation!),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => context.go('/simulator'),
                  icon: const Icon(Icons.calculate_outlined),
                  label: const Text('Simulate Financing'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.surface700, fontSize: 13.5),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.brandNavy,
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _DepreciationCard extends StatelessWidget {
  const _DepreciationCard({required this.depreciation});

  final VehicleDepreciationSummary depreciation;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_down_rounded, color: colors.scoringIndigo),
                const SizedBox(width: 8),
                const Text(
                  '3-Year Depreciation Projection',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandNavy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!depreciation.available)
              Text(
                depreciation.unavailableReason ??
                    'Depreciation projection not available for this vehicle.',
                style: const TextStyle(color: AppColors.surface700),
              )
            else ...[
              _SpecRow(
                'Annual Rate',
                '${depreciation.annualDepreciationRate?.toStringAsFixed(1) ?? '-'}%',
              ),
              _SpecRow(
                'Projected Value (3 yrs)',
                '${depreciation.currency ?? ''} '
                    '${depreciation.projectedValue3YearsAmount?.toStringAsFixed(0) ?? '-'}',
              ),
            ],
          ],
        ),
      ),
    );
  }
}
