import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/domain/result/result.dart';
import '../../../../core/presentation/widgets/sf_page_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/vehicle.dart';
import '../providers/catalog_providers.dart';

/// Side-by-side comparison screen for 2 to 3 selected vehicles.
class VehicleComparisonPage extends ConsumerWidget {
  const VehicleComparisonPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comparisonResult =
        ref.read(catalogControllerProvider.notifier).buildComparison();
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;

    return Scaffold(
      body: Column(
        children: [
          SfPageHeader(
            title: 'Compare Vehicles',
            subtitle: 'Side-by-side price and specs comparison',
            showBackButton: true,
            actions: [
              TextButton(
                onPressed: () {
                  ref
                      .read(catalogControllerProvider.notifier)
                      .clearComparison();
                  Navigator.of(context).pop();
                },
                child: const Text(
                  'Clear',
                  style: TextStyle(color: AppColors.brandPrimary),
                ),
              ),
            ],
          ),
          Expanded(
            child: switch (comparisonResult) {
        Err<VehicleComparison>(:final failure) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(failure.message, textAlign: TextAlign.center),
            ),
          ),
        Success<VehicleComparison>(:final value) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: value.vehicles.map((vehicle) {
                final isBestPrice =
                    vehicle.id == value.lowestPriceVehicleId;
                final isNewest = vehicle.id == value.newestYearVehicleId;
                final price = NumberFormat.currency(
                  symbol: '${vehicle.currency} ',
                  decimalDigits: 0,
                ).format(vehicle.priceAmount);

                return SizedBox(
                  width: 220,
                  child: Card(
                    margin: const EdgeInsets.only(right: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isBestPrice)
                            _HighlightBadge(
                              label: 'Best Price',
                              color: colors.success,
                              surface: colors.successSurface,
                            ),
                          if (isNewest)
                            _HighlightBadge(
                              label: 'Newest Model',
                              color: AppColors.brandAccent,
                              surface: AppColors.primary50,
                            ),
                          const SizedBox(height: 8),
                          Text(
                            vehicle.displayName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandNavy,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            price,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandPrimary,
                            ),
                          ),
                          const Divider(height: 24),
                          _CompareField('Condition', vehicle.condition.apiValue),
                          _CompareField(
                            'Mileage',
                            vehicle.mileage != null
                                ? '${vehicle.mileage} km'
                                : '-',
                          ),
                          _CompareField(
                            'Transmission',
                            vehicle.transmission ?? '-',
                          ),
                          _CompareField('Engine', vehicle.engine ?? '-'),
                          _CompareField(
                            'Inspection',
                            vehicle.inspectionVerified ? 'Verified' : 'Standard',
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      },
          ),
        ],
      ),
    );
  }
}

class _HighlightBadge extends StatelessWidget {
  const _HighlightBadge({
    required this.label,
    required this.color,
    required this.surface,
  });

  final String label;
  final Color color;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _CompareField extends StatelessWidget {
  const _CompareField(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.surface700),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.brandNavy,
            ),
          ),
        ],
      ),
    );
  }
}
