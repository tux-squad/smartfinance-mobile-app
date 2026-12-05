import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/domain/result/result.dart';
import '../../../../core/presentation/widgets/sf_page_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../crm/domain/entities/crm_entities.dart';
import '../../../financing/presentation/providers/financing_providers.dart';
import '../../../profiles/presentation/providers/profile_providers.dart';
import '../../../projections/domain/entities/depreciation_entities.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/value_objects/catalog_value_objects.dart';
import '../controllers/catalog_controller.dart';

/// Vehicle detail page displaying specifications and 3-year depreciation summary
/// with a minimalist layout and collapsible SmartFinance Drive header.
class VehicleDetailPage extends ConsumerWidget {
  const VehicleDetailPage({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDetail = ref.watch(vehicleDetailProvider(vehicleId));
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;

    final headerTitle = asyncDetail.maybeWhen(
      data: (data) => '${data.vehicle.brand} ${data.vehicle.model}',
      orElse: () => 'Vehicle Details',
    );
    final headerSubtitle = asyncDetail.maybeWhen(
      data: (data) =>
          '${data.vehicle.manufactureYear} · ${data.vehicle.condition.apiValue}',
      orElse: () => 'Specifications & 3-year depreciation forecast',
    );

    return Scaffold(
      backgroundColor: AppColors.surface50,
      body: SfCollapsibleHeaderBody(
        header: SfPageHeader(
          title: headerTitle,
          subtitle: headerSubtitle,
          showBackButton: true,
        ),
        body: asyncDetail.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: colors.danger,
                  ),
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
    );
  }
}

class _DetailBody extends ConsumerStatefulWidget {
  const _DetailBody({required this.vehicle, required this.depreciation});

  final Vehicle vehicle;
  final VehicleDepreciationSummary? depreciation;

  @override
  ConsumerState<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends ConsumerState<_DetailBody> {
  int _activeImageIndex = 0;

  List<String> get _galleryUrls {
    final urls = widget.vehicle.images
        .where((url) => url.startsWith('http'))
        .toList(growable: false);
    if (urls.isNotEmpty) return urls;
    final fallback = widget.vehicle.imagePath;
    if (fallback != null && fallback.startsWith('http')) return [fallback];
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = widget.vehicle;
    final depreciation = widget.depreciation;
    final priceFormatted = NumberFormat.currency(
      symbol: '${vehicle.currency} ',
      decimalDigits: 0,
    ).format(vehicle.priceAmount);
    final gallery = _galleryUrls;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        _VehicleHeroGallery(
          vehicle: vehicle,
          gallery: gallery,
          activeIndex: _activeImageIndex,
          onPageChanged: (index) => setState(() => _activeImageIndex = index),
        ),
        const SizedBox(height: 18),
        _HeaderSummaryBlock(
          vehicle: vehicle,
          priceFormatted: priceFormatted,
        ),
        const SizedBox(height: 18),
        _MinimalSectionCard(
          title: 'Specifications',
          icon: Icons.tune_rounded,
          children: [
            _SpecRow('Condition', vehicle.condition.apiValue),
            _SpecRow(
              'Mileage',
              vehicle.mileage != null
                  ? '${NumberFormat.decimalPattern().format(vehicle.mileage)} km'
                  : '-',
            ),
            _SpecRow('Transmission', vehicle.transmission ?? '-'),
            _SpecRow('Engine', vehicle.engine ?? '-'),
            _SpecRow('Traction', vehicle.traction ?? '-', showDivider: false),
          ],
        ),
        if (depreciation != null) ...[
          const SizedBox(height: 14),
          _DepreciationCard(depreciation: depreciation),
        ],
        const SizedBox(height: 20),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: () => context.go('/simulator?vehicleId=${vehicle.id}'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.brandPrimary,
              foregroundColor: AppColors.surface0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: const Icon(Icons.calculate_outlined, size: 20),
            label: const Text('Simulate Financing'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () => _openContactDealershipSheet(context, vehicle),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.brandPrimary,
              backgroundColor: AppColors.surface0,
              side: const BorderSide(color: AppColors.surface200),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: const Icon(Icons.storefront_outlined, size: 20),
            label: const Text('Contact Dealership'),
          ),
        ),
      ],
    );
  }

  Future<void> _openContactDealershipSheet(
    BuildContext context,
    Vehicle vehicle,
  ) async {
    final profile = ref.read(profileControllerProvider).profile;
    final nameCtrl = TextEditingController(
      text: profile?.fullLegalNames ?? '',
    );
    final emailCtrl = TextEditingController(text: profile?.email ?? '');
    final phoneCtrl = TextEditingController(
      text: profile != null
          ? '${profile.phoneCountryCode}${profile.mobilePhone}'
          : '',
    );
    var isSending = false;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  14,
                  16,
                  16 + MediaQuery.of(ctx).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.surface200,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Contact Dealership',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandNavy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Send an inquiry for ${vehicle.displayName}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.surface700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'Phone'),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: isSending
                              ? null
                              : () async {
                                  setModalState(() => isSending = true);
                                  final res = await ref
                                      .read(createProspectUseCaseProvider)
                                      .call(
                                        CreateProspectCommand(
                                          fullName: nameCtrl.text,
                                          email: emailCtrl.text,
                                          phone: phoneCtrl.text,
                                          interestedVehicleId: vehicle.id,
                                        ),
                                      );
                                  if (!ctx.mounted) return;
                                  setModalState(() => isSending = false);
                                  switch (res) {
                                    case Success<Prospect>():
                                      Navigator.of(sheetCtx).pop();
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Inquiry sent to dealership!',
                                            ),
                                            behavior: SnackBarBehavior.floating,
                                            backgroundColor:
                                                AppColors.brandNavy,
                                          ),
                                        );
                                      }
                                    case Err<Prospect>(:final failure):
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(failure.message),
                                          behavior: SnackBarBehavior.floating,
                                          backgroundColor: AppColors.red,
                                        ),
                                      );
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.brandPrimary,
                            foregroundColor: AppColors.surface0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            isSending ? 'Sending...' : 'Send Inquiry',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _VehicleHeroGallery extends StatelessWidget {
  const _VehicleHeroGallery({
    required this.vehicle,
    required this.gallery,
    required this.activeIndex,
    required this.onPageChanged,
  });

  final Vehicle vehicle;
  final List<String> gallery;
  final int activeIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final isNew = vehicle.condition == VehicleCondition.newVehicle;

    return Container(
      height: 224,
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surface200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'vehicle_image_${vehicle.id}',
              child: gallery.isNotEmpty
                  ? PageView.builder(
                      itemCount: gallery.length,
                      onPageChanged: onPageChanged,
                      itemBuilder: (context, index) => Image.network(
                        gallery[index],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) =>
                            const _PhotoFallback(),
                      ),
                    )
                  : const _PhotoFallback(),
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Row(
                children: [
                  _OverlayPill(
                    label: vehicle.condition.apiValue,
                    background: isNew
                        ? AppColors.brandPrimary
                        : AppColors.brandNavy.withValues(alpha: 0.85),
                    foreground: AppColors.surface0,
                  ),
                  if (vehicle.inspectionVerified) ...[
                    const SizedBox(width: 6),
                    _OverlayPill(
                      label: 'Verified',
                      icon: Icons.verified_rounded,
                      background: AppColors.surface0.withValues(alpha: 0.92),
                      foreground: AppColors.brandNavy,
                    ),
                  ],
                ],
              ),
            ),
            if (gallery.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    gallery.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: index == activeIndex ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: index == activeIndex
                            ? AppColors.surface0
                            : AppColors.surface0.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary50,
      child: const Center(
        child: Icon(
          Icons.directions_car_filled_rounded,
          size: 68,
          color: AppColors.primary300,
        ),
      ),
    );
  }
}

class _OverlayPill extends StatelessWidget {
  const _OverlayPill({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderSummaryBlock extends StatelessWidget {
  const _HeaderSummaryBlock({
    required this.vehicle,
    required this.priceFormatted,
  });

  final Vehicle vehicle;
  final String priceFormatted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            vehicle.displayName,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: AppColors.brandNavy,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            priceFormatted,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.brandPrimary,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuickInfoChip(
                icon: Icons.calendar_today_rounded,
                label: '${vehicle.manufactureYear}',
              ),
              if (vehicle.mileage != null)
                _QuickInfoChip(
                  icon: Icons.speed_rounded,
                  label:
                      '${NumberFormat.decimalPattern().format(vehicle.mileage)} km',
                ),
              if (vehicle.transmission != null)
                _QuickInfoChip(
                  icon: Icons.settings_rounded,
                  label: vehicle.transmission!,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickInfoChip extends StatelessWidget {
  const _QuickInfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.surface700),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.brandNavy,
            ),
          ),
        ],
      ),
    );
  }
}

class _MinimalSectionCard extends StatelessWidget {
  const _MinimalSectionCard({
    required this.title,
    required this.icon,
    required this.children,
    this.iconColor = AppColors.brandPrimary,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow(this.label, this.value, {this.showDivider = true});

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.surface700,
                  fontSize: 13.5,
                ),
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
        ),
        if (showDivider)
          const Divider(height: 1, thickness: 1, color: AppColors.surface100),
      ],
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

    return _MinimalSectionCard(
      title: '3-Year Depreciation Projection',
      icon: Icons.trending_down_rounded,
      iconColor: colors.scoringIndigo,
      children: [
        if (!depreciation.available)
          Text(
            depreciation.unavailableReason ??
                'Depreciation projection not available for this vehicle.',
            style: const TextStyle(
              color: AppColors.surface700,
              fontSize: 13.5,
            ),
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
            showDivider: false,
          ),
        ],
      ],
    );
  }
}
