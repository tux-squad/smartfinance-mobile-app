import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/presentation/widgets/sf_page_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/financing_entities.dart';
import '../controllers/simulator_controller.dart';
import '../providers/financing_providers.dart';

/// Credit Simulator page with instant monthly installment estimates,
/// full SBS French amortization schedule, multi-bank offers, and
/// collapsible SmartFinance Drive header.
class SimulatorPage extends ConsumerStatefulWidget {
  const SimulatorPage({this.preselectedVehicleId, super.key});

  final String? preselectedVehicleId;

  @override
  ConsumerState<SimulatorPage> createState() => _SimulatorPageState();
}

class _SimulatorPageState extends ConsumerState<SimulatorPage> {
  bool _showAdvanced = false;
  bool _showAllPeriods = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(simulatorControllerProvider.notifier)
          .loadInitial(preselectedVehicleId: widget.preselectedVehicleId);
    });
  }

  @override
  void didUpdateWidget(covariant SimulatorPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.preselectedVehicleId != null &&
        widget.preselectedVehicleId != oldWidget.preselectedVehicleId) {
      ref
          .read(simulatorControllerProvider.notifier)
          .loadInitial(preselectedVehicleId: widget.preselectedVehicleId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(simulatorControllerProvider);
    final controller = ref.read(simulatorControllerProvider.notifier);
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;

    ref.listen<SimulatorState>(simulatorControllerProvider, (prev, next) {
      if (next.infoMessage != null && next.infoMessage != prev?.infoMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.infoMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.brandNavy,
          ),
        );
      }
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: colors.danger,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.surface50,
      body: SfCollapsibleHeaderBody(
        header: SfPageHeader(
          title: 'Credit Simulator',
          subtitle: 'SBS French amortization, TCEA, VAN & TIR',
          actions: [
            _SavedSimulationsHeaderButton(
              count: state.savedSimulations.length,
              onTap: () => _openSavedSimulationsSheet(context, state),
            ),
          ],
        ),
        body: state.isLoadingInitial && state.vehicles.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () => controller.loadInitial(
                  preselectedVehicleId: state.selectedVehicle?.id,
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
                  children: [
                    _QuickEstimateHeroCard(state: state),
                    const SizedBox(height: 14),
                    _ConfigurationCard(
                      state: state,
                      showAdvanced: _showAdvanced,
                      onToggleAdvanced: () =>
                          setState(() => _showAdvanced = !_showAdvanced),
                      onPickVehicle: () => _openVehiclePicker(context, state),
                      onPickBank: () => _openBankPicker(context, state),
                      onSimulate: () => controller.runFullSimulation(),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: state.activeSimulation == null
                          ? const SizedBox.shrink()
                          : Padding(
                              key: ValueKey(state.activeSimulation!.id),
                              padding: const EdgeInsets.only(top: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _SimulationMetricsGrid(
                                    simulation: state.activeSimulation!,
                                    colors: colors,
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface0,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: AppColors.surface200,
                                      ),
                                    ),
                                    child: SwitchListTile.adaptive(
                                      contentPadding: EdgeInsets.zero,
                                      value: state.contactConsent,
                                      activeTrackColor: AppColors.brandPrimary,
                                      title: const Text(
                                        'Allow dealership contact',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.brandNavy,
                                        ),
                                      ),
                                      subtitle: const Text(
                                        'Share this simulation with the dealer to receive an offer',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.surface700,
                                        ),
                                      ),
                                      onChanged: state.isUpdatingConsent
                                          ? null
                                          : (val) => controller
                                              .toggleContactConsent(val),
                                    ),
                                  ),
                                  if (state.isLoadingOffers ||
                                      state.multiBankOffers.isNotEmpty) ...[
                                    const SizedBox(height: 14),
                                    _MultiBankOffersSection(
                                      simulationId: state.activeSimulation!.id,
                                      offers: state.multiBankOffers,
                                      isLoading: state.isLoadingOffers,
                                      isApplying: state.isApplying,
                                      onApply: (offer) =>
                                          controller.applyToBank(
                                        simulationId:
                                            state.activeSimulation!.id,
                                        financialEntityId:
                                            offer.financialEntityId,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 14),
                                  _PaymentScheduleSection(
                                    simulation: state.activeSimulation!,
                                    showAll: _showAllPeriods,
                                    onToggleShowAll: () => setState(
                                      () => _showAllPeriods = !_showAllPeriods,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Future<void> _openVehiclePicker(
    BuildContext context,
    SimulatorState state,
  ) async {
    if (state.vehicles.isEmpty) return;
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  'Select Vehicle',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandNavy,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: state.vehicles.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      color: AppColors.surface100,
                    ),
                    itemBuilder: (context, index) {
                      final vehicle = state.vehicles[index];
                      final selected = vehicle.id == state.selectedVehicle?.id;
                      final price = NumberFormat.currency(
                        symbol: '${vehicle.currency} ',
                        decimalDigits: 0,
                      ).format(vehicle.priceAmount);
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        leading: _VehicleThumbnail(
                          imageUrl: vehicle.images.isNotEmpty
                              ? vehicle.images.first
                              : vehicle.imagePath,
                        ),
                        title: Text(
                          vehicle.displayName,
                          style: TextStyle(
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w600,
                            color: AppColors.brandNavy,
                          ),
                        ),
                        subtitle: Text(
                          '$price · ${vehicle.condition.apiValue}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.surface700,
                          ),
                        ),
                        trailing: selected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.brandPrimary,
                              )
                            : null,
                        onTap: () {
                          Navigator.of(sheetCtx).pop();
                          ref
                              .read(simulatorControllerProvider.notifier)
                              .selectVehicle(vehicle);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openBankPicker(
    BuildContext context,
    SimulatorState state,
  ) async {
    if (state.financialEntities.isEmpty) return;
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  'Select Financial Entity',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandNavy,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: state.financialEntities.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      color: AppColors.surface100,
                    ),
                    itemBuilder: (context, index) {
                      final bank = state.financialEntities[index];
                      final selected = bank.id == state.selectedBank?.id;
                      final benchmark = bank.rateBenchmarks.isNotEmpty
                          ? '${bank.rateBenchmarks.first.annualRate.toStringAsFixed(1)}% TEA'
                          : 'RUC ${bank.ruc}';
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primary50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.account_balance_outlined,
                            size: 20,
                            color: AppColors.brandPrimary,
                          ),
                        ),
                        title: Text(
                          bank.name,
                          style: TextStyle(
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w600,
                            color: AppColors.brandNavy,
                          ),
                        ),
                        subtitle: Text(
                          benchmark,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.surface700,
                          ),
                        ),
                        trailing: selected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.brandPrimary,
                              )
                            : null,
                        onTap: () {
                          Navigator.of(sheetCtx).pop();
                          ref
                              .read(simulatorControllerProvider.notifier)
                              .selectBank(bank);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openSavedSimulationsSheet(
    BuildContext context,
    SimulatorState state,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  'Saved Simulations',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandNavy,
                  ),
                ),
                const SizedBox(height: 10),
                if (state.savedSimulations.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'No saved simulations yet. Run one to compare offers.',
                        style: TextStyle(color: AppColors.surface700),
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: state.savedSimulations.length,
                      separatorBuilder: (context, index) => const Divider(
                        height: 1,
                        color: AppColors.surface100,
                      ),
                      itemBuilder: (context, index) {
                        final sim = state.savedSimulations[index];
                        final isSelected =
                            sim.id == state.activeSimulation?.id;
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          title: Text(
                            sim.title,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: AppColors.brandNavy,
                            ),
                          ),
                          subtitle: Text(
                            '${sim.currency} ${sim.metrics.financedAmount.toStringAsFixed(0)} · '
                            '${sim.loanTermMonths}m · TCEA ${sim.metrics.tcea.toStringAsFixed(2)}%',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.surface700,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.red,
                              size: 20,
                            ),
                            onPressed: () {
                              ref
                                  .read(simulatorControllerProvider.notifier)
                                  .deleteSavedSimulation(sim.id);
                              Navigator.of(sheetCtx).pop();
                            },
                          ),
                          onTap: () {
                            Navigator.of(sheetCtx).pop();
                            ref
                                .read(simulatorControllerProvider.notifier)
                                .selectSavedSimulation(sim.id);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SavedSimulationsHeaderButton extends StatelessWidget {
  const _SavedSimulationsHeaderButton({
    required this.count,
    required this.onTap,
  });

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: AppColors.primary800,
        foregroundColor: AppColors.surface0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.primary700),
        ),
      ),
      icon: const Icon(Icons.history_rounded, size: 17),
      label: Text(
        'Saved ($count)',
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _QuickEstimateHeroCard extends StatelessWidget {
  const _QuickEstimateHeroCard({required this.state});

  final SimulatorState state;

  @override
  Widget build(BuildContext context) {
    final estimate = state.quickEstimate;
    final monthly = estimate?.estimatedMonthlyInstallment ?? 0;
    final financed = estimate?.financedAmount ??
        state.vehiclePrice * (1 - state.downPaymentPercentage / 100);
    final downAmount = estimate?.downPaymentAmount ??
        state.vehiclePrice * (state.downPaymentPercentage / 100);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brandNavy, AppColors.primary800],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary700),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Estimated Monthly Payment',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary200,
                ),
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: state.isEstimating
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary200,
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandPrimary.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${state.annualEffectiveRate.toStringAsFixed(1)}% TEA',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary100,
                          ),
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: monthly),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              final formatted = NumberFormat.currency(
                symbol: '${state.currency} ',
                decimalDigits: 2,
              ).format(value);
              return Text(
                formatted,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.surface0,
                  letterSpacing: -0.6,
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.primary700),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  label: 'Down Payment',
                  value: NumberFormat.currency(
                    symbol: '${state.currency} ',
                    decimalDigits: 0,
                  ).format(downAmount),
                ),
              ),
              Expanded(
                child: _HeroStat(
                  label: 'Financed',
                  value: NumberFormat.currency(
                    symbol: '${state.currency} ',
                    decimalDigits: 0,
                  ).format(financed),
                ),
              ),
              Expanded(
                child: _HeroStat(
                  label: 'Term',
                  value: '${state.loanTermMonths} mos',
                ),
              ),
            ],
          ),
          if (state.exchangeRate != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary950.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.primary700.withValues(alpha: 0.6),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.currency_exchange_rounded,
                    size: 13.5,
                    color: AppColors.primary200,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'FX ${state.exchangeRate!.baseCurrency}/${state.exchangeRate!.targetCurrency}: '
                      'S/ ${state.exchangeRate!.effectiveRate.toStringAsFixed(3)} '
                      '(Buy ${state.exchangeRate!.buyRate.toStringAsFixed(2)} · '
                      'Sell ${state.exchangeRate!.sellRate.toStringAsFixed(2)})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary100,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.primary200,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.surface0,
          ),
        ),
      ],
    );
  }
}

class _ConfigurationCard extends ConsumerWidget {
  const _ConfigurationCard({
    required this.state,
    required this.showAdvanced,
    required this.onToggleAdvanced,
    required this.onPickVehicle,
    required this.onPickBank,
    required this.onSimulate,
  });

  final SimulatorState state;
  final bool showAdvanced;
  final VoidCallback onToggleAdvanced;
  final VoidCallback onPickVehicle;
  final VoidCallback onPickBank;
  final VoidCallback onSimulate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(simulatorControllerProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SelectorTile(
            icon: Icons.directions_car_outlined,
            leading: state.selectedVehicle == null
                ? null
                : _VehicleThumbnail(
                    imageUrl: state.selectedVehicle!.images.isNotEmpty
                        ? state.selectedVehicle!.images.first
                        : state.selectedVehicle!.imagePath,
                    width: 52,
                    height: 38,
                  ),
            label: 'Vehicle',
            value: state.selectedVehicle?.displayName ?? 'Select a vehicle',
            onTap: onPickVehicle,
          ),
          const Divider(height: 20, color: AppColors.surface100),
          Row(
            children: [
              const Text(
                'Vehicle Price',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandNavy,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: AppColors.surface100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: ['USD', 'PEN'].map((curr) {
                    final active = state.currency.toUpperCase() == curr;
                    return GestureDetector(
                      onTap: () => controller.toggleCurrency(curr),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.surface0
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          curr,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: active
                                ? AppColors.brandPrimary
                                : AppColors.surface700,
                          ),
                        ),
                      ),
                    );
                  }).toList(growable: false),
                ),
              ),
              const SizedBox(width: 8),
              _InlineNumericPill(
                value: state.vehiclePrice,
                prefix: '${state.currency} ',
                decimals: 0,
                min: 1000,
                max: 2000000,
                onSubmitted: (v) {
                  controller.updateParameters(vehiclePrice: v);
                  controller.estimateInstallment();
                },
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.surface100),
          _SelectorTile(
            icon: Icons.account_balance_outlined,
            label: 'Financial Entity',
            value: state.selectedBank?.name ?? 'Select a bank',
            onTap: onPickBank,
          ),
          const Divider(height: 20, color: AppColors.surface100),
          _SliderRow(
            label: 'Down Payment',
            value: state.downPaymentPercentage,
            suffix: '%',
            decimals: 0,
            min: 0,
            max: 70,
            divisions: 14,
            onChanged: (v) => controller.updateParameters(
              downPaymentPercentage: v,
            ),
            onChangeEnd: (_) => controller.estimateInstallment(),
            onManualSubmit: (v) {
              controller.updateParameters(downPaymentPercentage: v);
              controller.estimateInstallment();
            },
          ),
          const SizedBox(height: 10),
          _SliderRow(
            label: 'Annual Rate (TEA)',
            value: state.annualEffectiveRate.clamp(5, 30),
            rawValue: state.annualEffectiveRate,
            suffix: '%',
            decimals: 1,
            min: 5,
            max: 30,
            divisions: 50,
            onChanged: (v) => controller.updateParameters(
              annualEffectiveRate: v,
            ),
            onChangeEnd: (_) => controller.estimateInstallment(),
            onManualSubmit: (v) {
              controller.updateParameters(annualEffectiveRate: v);
              controller.estimateInstallment();
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                'Loan Term',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandNavy,
                ),
              ),
              const Spacer(),
              _InlineNumericPill(
                value: state.loanTermMonths.toDouble(),
                suffix: ' mos',
                decimals: 0,
                min: 6,
                max: 120,
                onSubmitted: (v) {
                  controller.updateParameters(loanTermMonths: v.round());
                  controller.estimateInstallment();
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          _LoanTermSegmentedBar(
            selectedMonths: state.loanTermMonths,
            onSelect: (months) {
              controller.updateParameters(loanTermMonths: months);
              controller.estimateInstallment();
            },
          ),
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onToggleAdvanced,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  const Text(
                    'Advanced SBS Options (Balloon & Grace)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                  const Spacer(),
                  AnimatedRotation(
                    turns: showAdvanced ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            child: showAdvanced
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SliderRow(
                          label: 'Balloon Payment',
                          value: state.balloonPaymentPercentage.clamp(0, 40),
                          rawValue: state.balloonPaymentPercentage,
                          suffix: '%',
                          decimals: 0,
                          min: 0,
                          max: 40,
                          divisions: 8,
                          onChanged: (v) => controller.updateParameters(
                            balloonPaymentPercentage: v,
                          ),
                          onManualSubmit: (v) => controller.updateParameters(
                            balloonPaymentPercentage: v,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Grace Period Type',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandNavy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: ['NONE', 'PARTIAL', 'TOTAL'].map((type) {
                            final selected = state.gracePeriodType == type;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: GestureDetector(
                                  onTap: () => controller.updateParameters(
                                    gracePeriodType: type,
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.brandNavy
                                          : AppColors.surface50,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.brandNavy
                                            : AppColors.surface200,
                                      ),
                                    ),
                                    child: Text(
                                      type,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? AppColors.surface0
                                            : AppColors.brandNavy,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(growable: false),
                        ),
                        if (state.gracePeriodType != 'NONE') ...[
                          const SizedBox(height: 10),
                          _SliderRow(
                            label: 'Grace Months',
                            value: state.gracePeriodMonths.clamp(1, 6).toDouble(),
                            suffix: 'm',
                            decimals: 0,
                            min: 1,
                            max: 6,
                            divisions: 5,
                            onChanged: (v) => controller.updateParameters(
                              gracePeriodMonths: v.round(),
                            ),
                            onManualSubmit: (v) => controller.updateParameters(
                              gracePeriodMonths: v.round(),
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: state.isSimulating ? null : onSimulate,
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
              icon: state.isSimulating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.surface0,
                      ),
                    )
                  : const Icon(Icons.auto_graph_rounded, size: 20),
              label: Text(
                state.isSimulating
                    ? 'Calculating SBS Schedule...'
                    : 'Generate Full SBS Simulation',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectorTile extends StatelessWidget {
  const _SelectorTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.leading,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            leading ??
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 19, color: AppColors.brandPrimary),
                ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.surface700,
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandNavy,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.surface700,
            ),
          ],
        ),
      ),
    );
  }
}

class _VehicleThumbnail extends StatelessWidget {
  const _VehicleThumbnail({
    required this.imageUrl,
    this.width = 56,
    this.height = 42,
  });

  final String? imageUrl;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hasValidUrl = imageUrl != null && imageUrl!.startsWith('http');

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: width,
        height: height,
        color: AppColors.primary50,
        child: hasValidUrl
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => const Icon(
                  Icons.directions_car_filled_rounded,
                  size: 20,
                  color: AppColors.primary400,
                ),
              )
            : const Icon(
                Icons.directions_car_filled_rounded,
                size: 20,
                color: AppColors.primary400,
              ),
      ),
    );
  }
}

class _LoanTermSegmentedBar extends StatelessWidget {
  const _LoanTermSegmentedBar({
    required this.selectedMonths,
    required this.onSelect,
  });

  final int selectedMonths;
  final ValueChanged<int> onSelect;

  static const _presets = [24, 36, 48, 60];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Row(
        children: _presets.map((months) {
          final selected = selectedMonths == months;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(months),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? AppColors.surface0 : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: AppColors.brandNavy.withValues(alpha: 0.08),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  '${months}m',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? AppColors.brandPrimary
                        : AppColors.surface700,
                  ),
                ),
              ),
            ),
          );
        }).toList(growable: false),
      ),
    );
  }
}

class _InlineNumericPill extends StatefulWidget {
  const _InlineNumericPill({
    required this.value,
    required this.min,
    required this.max,
    required this.onSubmitted,
    this.prefix = '',
    this.suffix = '',
    this.decimals = 0,
  });

  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onSubmitted;
  final String prefix;
  final String suffix;
  final int decimals;

  @override
  State<_InlineNumericPill> createState() => _InlineNumericPillState();
}

class _InlineNumericPillState extends State<_InlineNumericPill> {
  bool _editing = false;
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus && _editing) {
      _commit();
    }
  }

  void _startEditing() {
    _controller.text = widget.value.toStringAsFixed(widget.decimals);
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _commit() {
    final parsed = double.tryParse(_controller.text.replaceAll(',', '.').trim());
    setState(() => _editing = false);
    if (parsed != null) {
      final clamped = parsed.clamp(widget.min, widget.max).toDouble();
      widget.onSubmitted(clamped);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_editing) {
      return SizedBox(
        width: 108,
        height: 30,
        child: TextField(
          controller: _controller,
          focusNode: _focusNode,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textAlign: TextAlign.right,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.brandPrimary,
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            filled: true,
            fillColor: AppColors.primary50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.brandPrimary),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.brandPrimary),
            ),
          ),
          onSubmitted: (_) => _commit(),
        ),
      );
    }

    final formatted = widget.decimals == 0 && widget.value >= 1000
        ? NumberFormat.decimalPattern().format(widget.value.round())
        : widget.value.toStringAsFixed(widget.decimals);

    return GestureDetector(
      onTap: _startEditing,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primary50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.primary100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${widget.prefix}$formatted${widget.suffix}',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.brandPrimary,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.edit_rounded,
              size: 11,
              color: AppColors.brandPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.onManualSubmit,
    this.rawValue,
    this.suffix = '',
    this.decimals = 0,
    this.onChangeEnd,
  });

  final String label;
  final double value;
  final double? rawValue;
  final String suffix;
  final int decimals;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;
  final ValueChanged<double> onManualSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.brandNavy,
              ),
            ),
            const Spacer(),
            _InlineNumericPill(
              value: rawValue ?? value,
              suffix: suffix,
              decimals: decimals,
              min: min,
              max: max,
              onSubmitted: onManualSubmit,
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.brandPrimary,
            inactiveTrackColor: AppColors.surface200,
            thumbColor: AppColors.brandPrimary,
            overlayColor: AppColors.brandPrimary.withValues(alpha: 0.14),
            trackHeight: 4,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
      ],
    );
  }
}

class _SimulationMetricsGrid extends StatelessWidget {
  const _SimulationMetricsGrid({
    required this.simulation,
    required this.colors,
  });

  final CreditSimulation simulation;
  final SmartFinanceColors colors;

  @override
  Widget build(BuildContext context) {
    final m = simulation.metrics;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          simulation.title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.brandNavy,
          ),
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.85,
          children: [
            _AnimatedKpiTile(
              label: 'TCEA',
              value: m.tcea,
              suffix: '%',
              accent: AppColors.brandPrimary,
            ),
            _AnimatedKpiTile(
              label: 'TIR',
              value: m.tir,
              suffix: '%',
              accent: colors.scoringIndigo,
            ),
            _AnimatedKpiTile(
              label: 'VAN',
              value: m.van,
              prefix: '${simulation.currency} ',
              decimals: 0,
              accent: colors.success,
            ),
            _AnimatedKpiTile(
              label: 'Total Interest',
              value: m.totalInterest,
              prefix: '${simulation.currency} ',
              decimals: 0,
              accent: colors.warning,
            ),
          ],
        ),
      ],
    );
  }
}

class _AnimatedKpiTile extends StatelessWidget {
  const _AnimatedKpiTile({
    required this.label,
    required this.value,
    required this.accent,
    this.prefix = '',
    this.suffix = '',
    this.decimals = 2,
  });

  final String label;
  final double value;
  final Color accent;
  final String prefix;
  final String suffix;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.surface700,
            ),
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: value),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            builder: (context, animatedVal, _) {
              return Text(
                '$prefix${animatedVal.toStringAsFixed(decimals)}$suffix',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MultiBankOffersSection extends StatelessWidget {
  const _MultiBankOffersSection({
    required this.simulationId,
    required this.offers,
    required this.isLoading,
    required this.isApplying,
    required this.onApply,
  });

  final String simulationId;
  final List<MultiBankOffer> offers;
  final bool isLoading;
  final bool isApplying;
  final ValueChanged<MultiBankOffer> onApply;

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
          const Row(
            children: [
              Icon(
                Icons.compare_arrows_rounded,
                size: 18,
                color: AppColors.brandPrimary,
              ),
              SizedBox(width: 8),
              Text(
                'Partner Bank Offers',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            for (var i = 0; i < offers.length; i++) ...[
              if (i > 0)
                const Divider(height: 18, color: AppColors.surface100),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offers[i].financialEntityName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandNavy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${offers[i].currency} ${offers[i].estimatedMonthlyInstallment.toStringAsFixed(2)}/mo · '
                          '${offers[i].annualEffectiveRate.toStringAsFixed(1)}% TEA',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.surface700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: isApplying ? null : () => onApply(offers[i]),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      foregroundColor: AppColors.surface0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Apply',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}

class _PaymentScheduleSection extends StatelessWidget {
  const _PaymentScheduleSection({
    required this.simulation,
    required this.showAll,
    required this.onToggleShowAll,
  });

  final CreditSimulation simulation;
  final bool showAll;
  final VoidCallback onToggleShowAll;

  @override
  Widget build(BuildContext context) {
    final periods = simulation.paymentSchedule;
    final visibleCount = showAll ? periods.length : periods.length.clamp(0, 6);
    final dateFmt = DateFormat('MMM yyyy');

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
              const Icon(
                Icons.receipt_long_rounded,
                size: 18,
                color: AppColors.brandPrimary,
              ),
              const SizedBox(width: 8),
              Text(
                'SBS Payment Schedule (${periods.length} periods)',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < visibleCount; i++) ...[
            if (i > 0) const Divider(height: 16, color: AppColors.surface100),
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${periods[i].periodNumber}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandNavy,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateFmt.format(periods[i].dueDate),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandNavy,
                        ),
                      ),
                      Text(
                        'Principal ${periods[i].principalAmortizationAmount.toStringAsFixed(0)} · '
                        'Int ${periods[i].interestPaymentAmount.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.surface700,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${periods[i].currency} ${periods[i].totalInstallmentAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandPrimary,
                  ),
                ),
              ],
            ),
          ],
          if (periods.length > 6) ...[
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: onToggleShowAll,
                child: Text(
                  showAll
                      ? 'Show fewer periods'
                      : 'Show all ${periods.length} periods',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
