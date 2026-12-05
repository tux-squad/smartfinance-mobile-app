import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../../analytics/domain/entities/analytics_entities.dart';
import '../../../catalog/domain/entities/vehicle.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../iam/presentation/providers/iam_providers.dart';
import '../../../partners/domain/entities/partner_entities.dart';
import '../../domain/entities/financing_entities.dart';
import '../providers/financing_providers.dart';

/// Immutable UI state for the Credit Simulator & SBS Amortization workspace.
class SimulatorState extends Equatable {
  const SimulatorState({
    this.isLoadingInitial = false,
    this.isEstimating = false,
    this.isSimulating = false,
    this.isLoadingOffers = false,
    this.isApplying = false,
    this.isUpdatingConsent = false,
    this.contactConsent = false,
    this.vehicles = const [],
    this.financialEntities = const [],
    this.savedSimulations = const [],
    this.selectedVehicle,
    this.selectedBank,
    this.quickEstimate,
    this.activeSimulation,
    this.multiBankOffers = const [],
    this.exchangeRate,
    this.vehiclePrice = 24500,
    this.currency = 'USD',
    this.downPaymentPercentage = 20,
    this.balloonPaymentPercentage = 0,
    this.annualEffectiveRate = 12.5,
    this.loanTermMonths = 48,
    this.gracePeriodType = 'NONE',
    this.gracePeriodMonths = 0,
    this.errorMessage,
    this.infoMessage,
  });

  final bool isLoadingInitial;
  final bool isEstimating;
  final bool isSimulating;
  final bool isLoadingOffers;
  final bool isApplying;
  final bool isUpdatingConsent;
  final bool contactConsent;
  final List<Vehicle> vehicles;
  final List<FinancialEntity> financialEntities;
  final List<CreditSimulation> savedSimulations;
  final Vehicle? selectedVehicle;
  final FinancialEntity? selectedBank;
  final InstallmentEstimate? quickEstimate;
  final CreditSimulation? activeSimulation;
  final List<MultiBankOffer> multiBankOffers;
  final ExchangeRate? exchangeRate;
  final double vehiclePrice;
  final String currency;
  final double downPaymentPercentage;
  final double balloonPaymentPercentage;
  final double annualEffectiveRate;
  final int loanTermMonths;
  final String gracePeriodType;
  final int gracePeriodMonths;
  final String? errorMessage;
  final String? infoMessage;

  SimulatorState copyWith({
    bool? isLoadingInitial,
    bool? isEstimating,
    bool? isSimulating,
    bool? isLoadingOffers,
    bool? isApplying,
    bool? isUpdatingConsent,
    bool? contactConsent,
    List<Vehicle>? vehicles,
    List<FinancialEntity>? financialEntities,
    List<CreditSimulation>? savedSimulations,
    Vehicle? selectedVehicle,
    bool clearSelectedVehicle = false,
    FinancialEntity? selectedBank,
    bool clearSelectedBank = false,
    InstallmentEstimate? quickEstimate,
    CreditSimulation? activeSimulation,
    bool clearActiveSimulation = false,
    List<MultiBankOffer>? multiBankOffers,
    ExchangeRate? exchangeRate,
    double? vehiclePrice,
    String? currency,
    double? downPaymentPercentage,
    double? balloonPaymentPercentage,
    double? annualEffectiveRate,
    int? loanTermMonths,
    String? gracePeriodType,
    int? gracePeriodMonths,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return SimulatorState(
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      isEstimating: isEstimating ?? this.isEstimating,
      isSimulating: isSimulating ?? this.isSimulating,
      isLoadingOffers: isLoadingOffers ?? this.isLoadingOffers,
      isApplying: isApplying ?? this.isApplying,
      isUpdatingConsent: isUpdatingConsent ?? this.isUpdatingConsent,
      contactConsent: contactConsent ?? this.contactConsent,
      vehicles: vehicles ?? this.vehicles,
      financialEntities: financialEntities ?? this.financialEntities,
      savedSimulations: savedSimulations ?? this.savedSimulations,
      selectedVehicle: clearSelectedVehicle
          ? null
          : (selectedVehicle ?? this.selectedVehicle),
      selectedBank:
          clearSelectedBank ? null : (selectedBank ?? this.selectedBank),
      quickEstimate: quickEstimate ?? this.quickEstimate,
      activeSimulation: clearActiveSimulation
          ? null
          : (activeSimulation ?? this.activeSimulation),
      multiBankOffers: multiBankOffers ?? this.multiBankOffers,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      vehiclePrice: vehiclePrice ?? this.vehiclePrice,
      currency: currency ?? this.currency,
      downPaymentPercentage:
          downPaymentPercentage ?? this.downPaymentPercentage,
      balloonPaymentPercentage:
          balloonPaymentPercentage ?? this.balloonPaymentPercentage,
      annualEffectiveRate: annualEffectiveRate ?? this.annualEffectiveRate,
      loanTermMonths: loanTermMonths ?? this.loanTermMonths,
      gracePeriodType: gracePeriodType ?? this.gracePeriodType,
      gracePeriodMonths: gracePeriodMonths ?? this.gracePeriodMonths,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoadingInitial,
        isEstimating,
        isSimulating,
        isLoadingOffers,
        isApplying,
        isUpdatingConsent,
        contactConsent,
        vehicles,
        financialEntities,
        savedSimulations,
        selectedVehicle,
        selectedBank,
        quickEstimate,
        activeSimulation,
        multiBankOffers,
        exchangeRate,
        vehiclePrice,
        currency,
        downPaymentPercentage,
        balloonPaymentPercentage,
        annualEffectiveRate,
        loanTermMonths,
        gracePeriodType,
        gracePeriodMonths,
        errorMessage,
        infoMessage,
      ];
}

/// Controller managing quick installment estimates, full SBS simulations,
/// multi-bank comparisons, and one-tap credit applications.
class SimulatorController extends Notifier<SimulatorState> {
  @override
  SimulatorState build() => const SimulatorState();

  Future<void> loadInitial({String? preselectedVehicleId}) async {
    state = state.copyWith(isLoadingInitial: true, clearError: true);

    final vehiclesFuture = ref.read(searchVehiclesUseCaseProvider).call(size: 30);
    final banksFuture = ref.read(getFinancialEntitiesUseCaseProvider).call();
    final simsFuture = ref.read(getSimulationsUseCaseProvider).call(size: 20);
    final fxFuture = ref.read(getExchangeRateUseCaseProvider).call();

    final results = await Future.wait([
      vehiclesFuture,
      banksFuture,
      simsFuture,
      fxFuture,
    ]);
    final vehiclesRes = results[0] as Result<PaginatedResponse<Vehicle>>;
    final banksRes = results[1] as Result<List<FinancialEntity>>;
    final simsRes = results[2] as Result<PaginatedResponse<CreditSimulation>>;
    final fxRes = results[3] as Result<ExchangeRate>;

    final vehicles = switch (vehiclesRes) {
      Success<PaginatedResponse<Vehicle>>(:final value) => value.content,
      Err<PaginatedResponse<Vehicle>>() => <Vehicle>[],
    };
    final banks = switch (banksRes) {
      Success<List<FinancialEntity>>(:final value) => value,
      Err<List<FinancialEntity>>() => <FinancialEntity>[],
    };
    final simulations = switch (simsRes) {
      Success<PaginatedResponse<CreditSimulation>>(:final value) =>
        value.content,
      Err<PaginatedResponse<CreditSimulation>>() => <CreditSimulation>[],
    };
    final fxRate = switch (fxRes) {
      Success<ExchangeRate>(:final value) => value,
      Err<ExchangeRate>() => state.exchangeRate,
    };

    Vehicle? matchedVehicle = state.selectedVehicle;
    if (preselectedVehicleId != null && preselectedVehicleId.isNotEmpty) {
      matchedVehicle = vehicles
          .where((v) => v.id == preselectedVehicleId)
          .firstOrNull;
    } else if (matchedVehicle == null && vehicles.isNotEmpty) {
      matchedVehicle = vehicles.first;
    }

    final selectedBank = state.selectedBank ??
        (banks.isNotEmpty ? banks.first : null);
    final bankTea = _extractTea(selectedBank, matchedVehicle?.currency ?? state.currency);

    state = state.copyWith(
      isLoadingInitial: false,
      vehicles: vehicles,
      financialEntities: banks,
      savedSimulations: simulations,
      exchangeRate: fxRate,
      selectedVehicle: matchedVehicle,
      selectedBank: selectedBank,
      vehiclePrice: matchedVehicle?.priceAmount ?? state.vehiclePrice,
      currency: matchedVehicle?.currency ?? state.currency,
      annualEffectiveRate: bankTea ?? state.annualEffectiveRate,
    );

    await estimateInstallment();
  }

  double? _extractTea(FinancialEntity? bank, String currency) {
    if (bank == null || bank.rateBenchmarks.isEmpty) return null;
    final matching = bank.rateBenchmarks
        .where((b) => b.currency.toUpperCase() == currency.toUpperCase())
        .firstOrNull;
    return (matching ?? bank.rateBenchmarks.first).annualRate;
  }

  Future<void> selectVehicle(Vehicle vehicle) async {
    state = state.copyWith(
      selectedVehicle: vehicle,
      vehiclePrice: vehicle.priceAmount,
      currency: vehicle.currency,
      clearError: true,
      clearInfo: true,
    );
    await estimateInstallment();
  }

  Future<void> selectBank(FinancialEntity bank) async {
    final bankTea = _extractTea(bank, state.currency);
    state = state.copyWith(
      selectedBank: bank,
      annualEffectiveRate: bankTea ?? state.annualEffectiveRate,
      clearError: true,
      clearInfo: true,
    );
    await estimateInstallment();
  }

  Future<void> toggleCurrency(String targetCurrency) async {
    final normalized = targetCurrency.toUpperCase();
    if (normalized == state.currency.toUpperCase()) return;
    final rate = state.exchangeRate?.effectiveRate ?? 3.75;
    final convertedPrice = normalized == 'PEN'
        ? state.vehiclePrice * rate
        : state.vehiclePrice / rate;
    final bankTea = _extractTea(state.selectedBank, normalized);

    state = state.copyWith(
      currency: normalized,
      vehiclePrice: double.parse(convertedPrice.toStringAsFixed(0)),
      annualEffectiveRate: bankTea ?? state.annualEffectiveRate,
      clearError: true,
      clearInfo: true,
    );
    await estimateInstallment();
  }

  void updateParameters({
    double? vehiclePrice,
    String? currency,
    double? downPaymentPercentage,
    double? balloonPaymentPercentage,
    double? annualEffectiveRate,
    int? loanTermMonths,
    String? gracePeriodType,
    int? gracePeriodMonths,
  }) {
    final nextGraceType = gracePeriodType ?? state.gracePeriodType;
    final nextGraceMonths = nextGraceType == 'NONE'
        ? 0
        : (gracePeriodMonths ?? (state.gracePeriodMonths == 0 ? 2 : state.gracePeriodMonths));

    state = state.copyWith(
      vehiclePrice: vehiclePrice,
      currency: currency,
      downPaymentPercentage: downPaymentPercentage,
      balloonPaymentPercentage: balloonPaymentPercentage,
      annualEffectiveRate: annualEffectiveRate,
      loanTermMonths: loanTermMonths,
      gracePeriodType: nextGraceType,
      gracePeriodMonths: nextGraceMonths,
      clearError: true,
      clearInfo: true,
    );
  }

  Future<void> estimateInstallment() async {
    state = state.copyWith(isEstimating: true, clearError: true);

    final result = await ref.read(estimateInstallmentUseCaseProvider).call(
          vehiclePriceAmount: state.vehiclePrice,
          currency: state.currency,
          downPaymentPercentage: state.downPaymentPercentage,
          loanTermMonths: state.loanTermMonths,
          annualEffectiveRate: state.annualEffectiveRate,
        );

    switch (result) {
      case Success<InstallmentEstimate>(:final value):
        state = state.copyWith(
          isEstimating: false,
          quickEstimate: value,
        );
      case Err<InstallmentEstimate>(:final failure):
        state = state.copyWith(
          isEstimating: false,
          errorMessage: failure.message,
        );
    }
  }

  Future<void> runFullSimulation({String? customTitle}) async {
    final session = ref.read(authControllerProvider).session;
    final vehicle = state.selectedVehicle;
    final bank = state.selectedBank;

    if (session == null) {
      state = state.copyWith(
        errorMessage: 'Please sign in to create an SBS simulation.',
      );
      return;
    }
    if (vehicle == null) {
      state = state.copyWith(
        errorMessage: 'Select a vehicle from the catalog to simulate.',
      );
      return;
    }
    if (bank == null) {
      state = state.copyWith(
        errorMessage: 'Select a partner financial entity.',
      );
      return;
    }

    state = state.copyWith(
      isSimulating: true,
      clearError: true,
      clearInfo: true,
    );

    final title = (customTitle?.trim().isNotEmpty == true)
        ? customTitle!.trim()
        : '${vehicle.brand} ${vehicle.model} · ${state.loanTermMonths}m';

    final command = CreateSimulationCommand(
      title: title,
      userId: session.userId.toString(),
      vehicleId: vehicle.id,
      financialEntityId: bank.id,
      vehiclePriceAmount: state.vehiclePrice,
      currency: state.currency,
      downPaymentPercentage: state.downPaymentPercentage,
      balloonPaymentPercentage: state.balloonPaymentPercentage,
      annualEffectiveRate: state.annualEffectiveRate,
      loanTermMonths: state.loanTermMonths,
      gracePeriodType: state.gracePeriodType,
      gracePeriodMonths: state.gracePeriodMonths,
    );

    final result = await ref.read(createSimulationUseCaseProvider).call(command);
    switch (result) {
      case Success<CreditSimulation>(:final value):
        final updatedList = [
          value,
          ...state.savedSimulations.where((s) => s.id != value.id),
        ];
        state = state.copyWith(
          isSimulating: false,
          activeSimulation: value,
          savedSimulations: updatedList,
          infoMessage: 'SBS simulation generated successfully.',
        );
        await loadMultiBankOffers(value.id);
      case Err<CreditSimulation>(:final failure):
        state = state.copyWith(
          isSimulating: false,
          errorMessage: failure.message,
        );
    }
  }

  Future<void> loadMultiBankOffers(String simulationId) async {
    state = state.copyWith(isLoadingOffers: true);
    final result =
        await ref.read(getMultiBankOffersUseCaseProvider).call(simulationId);
    switch (result) {
      case Success<List<MultiBankOffer>>(:final value):
        state = state.copyWith(
          isLoadingOffers: false,
          multiBankOffers: value,
        );
      case Err<List<MultiBankOffer>>():
        state = state.copyWith(
          isLoadingOffers: false,
          multiBankOffers: const [],
        );
    }
  }

  Future<void> selectSavedSimulation(String simulationId) async {
    state = state.copyWith(isSimulating: true, clearError: true, clearInfo: true);
    final result =
        await ref.read(getSimulationDetailsUseCaseProvider).call(simulationId);
    switch (result) {
      case Success<CreditSimulation>(:final value):
        state = state.copyWith(
          isSimulating: false,
          activeSimulation: value,
        );
        await loadMultiBankOffers(value.id);
      case Err<CreditSimulation>(:final failure):
        state = state.copyWith(
          isSimulating: false,
          errorMessage: failure.message,
        );
    }
  }

  Future<void> deleteSavedSimulation(String simulationId) async {
    final result =
        await ref.read(deleteSimulationUseCaseProvider).call(simulationId);
    switch (result) {
      case Success<void>():
        final remaining = state.savedSimulations
            .where((s) => s.id != simulationId)
            .toList(growable: false);
        final clearedActive = state.activeSimulation?.id == simulationId;
        state = state.copyWith(
          savedSimulations: remaining,
          clearActiveSimulation: clearedActive,
          multiBankOffers: clearedActive ? const [] : state.multiBankOffers,
          infoMessage: 'Simulation deleted.',
        );
      case Err<void>(:final failure):
        state = state.copyWith(errorMessage: failure.message);
    }
  }

  Future<bool> applyToBank({
    required String simulationId,
    String? financialEntityId,
  }) async {
    state = state.copyWith(isApplying: true, clearError: true, clearInfo: true);
    final result = await ref.read(applyFromSimulationUseCaseProvider).call(
          simulationId,
          financialEntityId: financialEntityId,
        );
    switch (result) {
      case Success<CreditApplication>():
        state = state.copyWith(
          isApplying: false,
          infoMessage: 'Credit application submitted!',
        );
        return true;
      case Err<CreditApplication>(:final failure):
        state = state.copyWith(
          isApplying: false,
          errorMessage: failure.message,
        );
        return false;
    }
  }

  Future<void> toggleContactConsent(bool consent) async {
    final sim = state.activeSimulation;
    if (sim == null) return;

    state = state.copyWith(
      isUpdatingConsent: true,
      clearError: true,
      clearInfo: true,
    );

    final result =
        await ref.read(updateSimulationContactConsentUseCaseProvider).call(
              simulationId: sim.id,
              consent: consent,
            );

    switch (result) {
      case Success<bool>(:final value):
        state = state.copyWith(
          isUpdatingConsent: false,
          contactConsent: value,
          infoMessage: value
              ? 'Dealership contact consent enabled.'
              : 'Dealership contact consent disabled.',
        );
      case Err<bool>(:final failure):
        state = state.copyWith(
          isUpdatingConsent: false,
          errorMessage: failure.message,
        );
    }
  }
}
