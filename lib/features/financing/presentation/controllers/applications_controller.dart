import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../../catalog/domain/entities/vehicle.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../crm/domain/entities/crm_entities.dart';
import '../../../partners/domain/entities/partner_entities.dart';
import '../../domain/entities/financing_entities.dart';
import '../providers/financing_providers.dart';

/// Immutable UI state for Credit Applications and Test Drive Bookings.
class ApplicationsState extends Equatable {
  const ApplicationsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.isLoadingSlots = false,
    this.applications = const [],
    this.testDrives = const [],
    this.vehicles = const [],
    this.financialEntities = const [],
    this.dealerships = const [],
    this.suggestedSlots = const [],
    this.errorMessage,
    this.infoMessage,
  });

  final bool isLoading;
  final bool isSubmitting;
  final bool isLoadingSlots;
  final List<CreditApplication> applications;
  final List<TestDrive> testDrives;
  final List<Vehicle> vehicles;
  final List<FinancialEntity> financialEntities;
  final List<Dealership> dealerships;
  final List<DateTime> suggestedSlots;
  final String? errorMessage;
  final String? infoMessage;

  Vehicle? vehicleById(String id) =>
      vehicles.where((v) => v.id == id).firstOrNull;

  FinancialEntity? bankById(String id) =>
      financialEntities.where((b) => b.id == id).firstOrNull;

  Dealership? dealershipById(String id) =>
      dealerships.where((d) => d.id == id).firstOrNull;

  ApplicationsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    bool? isLoadingSlots,
    List<CreditApplication>? applications,
    List<TestDrive>? testDrives,
    List<Vehicle>? vehicles,
    List<FinancialEntity>? financialEntities,
    List<Dealership>? dealerships,
    List<DateTime>? suggestedSlots,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return ApplicationsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLoadingSlots: isLoadingSlots ?? this.isLoadingSlots,
      applications: applications ?? this.applications,
      testDrives: testDrives ?? this.testDrives,
      vehicles: vehicles ?? this.vehicles,
      financialEntities: financialEntities ?? this.financialEntities,
      dealerships: dealerships ?? this.dealerships,
      suggestedSlots: suggestedSlots ?? this.suggestedSlots,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        isLoadingSlots,
        applications,
        testDrives,
        vehicles,
        financialEntities,
        dealerships,
        suggestedSlots,
        errorMessage,
        infoMessage,
      ];
}

/// Controller managing buyer credit applications and dealership test drives.
class ApplicationsController extends Notifier<ApplicationsState> {
  @override
  ApplicationsState build() => const ApplicationsState();

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);

    final appsFuture = ref.read(getMyCreditApplicationsUseCaseProvider).call();
    final drivesFuture = ref.read(getMyTestDrivesUseCaseProvider).call();
    final vehiclesFuture = ref.read(searchVehiclesUseCaseProvider).call(size: 30);
    final banksFuture = ref.read(getFinancialEntitiesUseCaseProvider).call();
    final dealersFuture = ref.read(getDealershipsUseCaseProvider).call(size: 30);

    final results = await Future.wait([
      appsFuture,
      drivesFuture,
      vehiclesFuture,
      banksFuture,
      dealersFuture,
    ]);

    final appsRes = results[0] as Result<List<CreditApplication>>;
    final drivesRes = results[1] as Result<List<TestDrive>>;
    final vehiclesRes = results[2] as Result<PaginatedResponse<Vehicle>>;
    final banksRes = results[3] as Result<List<FinancialEntity>>;
    final dealersRes = results[4] as Result<PaginatedResponse<Dealership>>;

    final apps = switch (appsRes) {
      Success<List<CreditApplication>>(:final value) => value,
      Err<List<CreditApplication>>() => state.applications,
    };
    final drives = switch (drivesRes) {
      Success<List<TestDrive>>(:final value) => value,
      Err<List<TestDrive>>() => state.testDrives,
    };
    final vehicles = switch (vehiclesRes) {
      Success<PaginatedResponse<Vehicle>>(:final value) => value.content,
      Err<PaginatedResponse<Vehicle>>() => state.vehicles,
    };
    final banks = switch (banksRes) {
      Success<List<FinancialEntity>>(:final value) => value,
      Err<List<FinancialEntity>>() => state.financialEntities,
    };
    final dealers = switch (dealersRes) {
      Success<PaginatedResponse<Dealership>>(:final value) => value.content,
      Err<PaginatedResponse<Dealership>>() => state.dealerships,
    };

    String? errorMsg;
    if (appsRes case Err<List<CreditApplication>>(:final failure)) {
      errorMsg = failure.message;
    } else if (drivesRes case Err<List<TestDrive>>(:final failure)) {
      errorMsg = failure.message;
    }

    state = state.copyWith(
      isLoading: false,
      applications: apps,
      testDrives: drives,
      vehicles: vehicles,
      financialEntities: banks,
      dealerships: dealers,
      errorMessage: errorMsg,
    );
  }

  Future<bool> submitCreditApplication({
    required String vehicleId,
    required String financialEntityId,
    required double requestedAmount,
    required int termMonths,
    required double monthlyIncome,
    required String currency,
    required String employmentStatus,
  }) async {
    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearInfo: true,
    );

    final result = await ref.read(submitCreditApplicationUseCaseProvider).call(
          CreateCreditApplicationCommand(
            vehicleId: vehicleId,
            financialEntityId: financialEntityId,
            requestedAmount: requestedAmount,
            termMonths: termMonths,
            monthlyIncome: monthlyIncome,
            currency: currency,
            employmentStatus: employmentStatus,
          ),
        );

    switch (result) {
      case Success<CreditApplication>(:final value):
        state = state.copyWith(
          isSubmitting: false,
          applications: [value, ...state.applications],
          infoMessage: 'Credit application submitted!',
        );
        return true;
      case Err<CreditApplication>(:final failure):
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: failure.message,
        );
        return false;
    }
  }

  Future<void> loadSuggestedSlots({
    required String dealershipId,
    required DateTime date,
  }) async {
    state = state.copyWith(isLoadingSlots: true);
    final result = await ref.read(getSuggestedTestDriveSlotsUseCaseProvider).call(
          dealershipId: dealershipId,
          date: date,
        );
    switch (result) {
      case Success<List<DateTime>>(:final value):
        state = state.copyWith(
          isLoadingSlots: false,
          suggestedSlots: value,
        );
      case Err<List<DateTime>>():
        state = state.copyWith(
          isLoadingSlots: false,
          suggestedSlots: const [],
        );
    }
  }

  Future<bool> scheduleTestDrive({
    required String vehicleId,
    required String dealershipId,
    required DateTime scheduledDateTime,
    String? notes,
    bool reminderConsent = true,
  }) async {
    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearInfo: true,
    );

    final result = await ref.read(scheduleTestDriveUseCaseProvider).call(
          ScheduleTestDriveCommand(
            vehicleId: vehicleId,
            dealershipId: dealershipId,
            scheduledDateTime: scheduledDateTime,
            notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
            reminderConsent: reminderConsent,
          ),
        );

    switch (result) {
      case Success<TestDrive>(:final value):
        state = state.copyWith(
          isSubmitting: false,
          testDrives: [value, ...state.testDrives],
          infoMessage: 'Test drive scheduled!',
        );
        return true;
      case Err<TestDrive>(:final failure):
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: failure.message,
        );
        return false;
    }
  }

  Future<void> cancelTestDrive(String id) async {
    final result = await ref.read(cancelTestDriveUseCaseProvider).call(id);
    switch (result) {
      case Success<void>():
        state = state.copyWith(
          testDrives: state.testDrives
              .where((d) => d.id != id)
              .toList(growable: false),
          infoMessage: 'Test drive cancelled.',
        );
      case Err<void>(:final failure):
        state = state.copyWith(errorMessage: failure.message);
    }
  }
}
