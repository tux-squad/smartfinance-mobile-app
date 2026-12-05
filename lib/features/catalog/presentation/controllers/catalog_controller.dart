import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../../projections/domain/entities/depreciation_entities.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/value_objects/catalog_value_objects.dart';
import '../providers/catalog_providers.dart';

/// Immutable state for buyer catalog exploration and side-by-side comparison.
class CatalogState extends Equatable {
  const CatalogState({
    this.vehicles = const [],
    this.brands = const [],
    this.selectedBrand,
    this.selectedCondition,
    this.searchModel = '',
    this.currentPage = 0,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.comparisonIds = const [],
  });

  final List<Vehicle> vehicles;
  final List<String> brands;
  final String? selectedBrand;
  final VehicleCondition? selectedCondition;
  final String searchModel;
  final int currentPage;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final List<String> comparisonIds;

  List<Vehicle> get selectedComparisonVehicles =>
      vehicles.where((v) => comparisonIds.contains(v.id)).toList();

  CatalogState copyWith({
    List<Vehicle>? vehicles,
    List<String>? brands,
    String? selectedBrand,
    bool clearBrand = false,
    VehicleCondition? selectedCondition,
    bool clearCondition = false,
    String? searchModel,
    int? currentPage,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
    List<String>? comparisonIds,
  }) {
    return CatalogState(
      vehicles: vehicles ?? this.vehicles,
      brands: brands ?? this.brands,
      selectedBrand: clearBrand ? null : (selectedBrand ?? this.selectedBrand),
      selectedCondition: clearCondition
          ? null
          : (selectedCondition ?? this.selectedCondition),
      searchModel: searchModel ?? this.searchModel,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      comparisonIds: comparisonIds ?? this.comparisonIds,
    );
  }

  @override
  List<Object?> get props => [
        vehicles,
        brands,
        selectedBrand,
        selectedCondition,
        searchModel,
        currentPage,
        hasMore,
        isLoading,
        isLoadingMore,
        errorMessage,
        comparisonIds,
      ];
}

/// Riverpod controller for searching vehicles, filtering, and comparing.
class CatalogController extends Notifier<CatalogState> {
  @override
  CatalogState build() => const CatalogState();

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final results = await Future.wait([
      ref.read(getVehicleBrandsUseCaseProvider)(),
      ref.read(searchVehiclesUseCaseProvider)(
        brand: state.selectedBrand,
        condition: state.selectedCondition,
        model: state.searchModel,
        page: 0,
      ),
    ]);

    final brandsResult = results[0] as Result<List<String>>;
    final vehiclesResult = results[1] as Result<PaginatedResponse<Vehicle>>;

    final brands = switch (brandsResult) {
      Success<List<String>>(:final value) => value,
      Err<List<String>>() => state.brands,
    };

    switch (vehiclesResult) {
      case Success<PaginatedResponse<Vehicle>>(:final value):
        state = state.copyWith(
          brands: brands,
          vehicles: value.content,
          currentPage: value.pageNumber,
          hasMore: !value.isLast,
          isLoading: false,
        );
      case Err<PaginatedResponse<Vehicle>>(:final failure):
        state = state.copyWith(
          brands: brands,
          isLoading: false,
          errorMessage: failure.message,
        );
    }
  }

  Future<void> applyFilters({
    String? brand,
    bool clearBrand = false,
    VehicleCondition? condition,
    bool clearCondition = false,
    String? searchModel,
  }) async {
    state = state.copyWith(
      selectedBrand: brand,
      clearBrand: clearBrand,
      selectedCondition: condition,
      clearCondition: clearCondition,
      searchModel: searchModel,
      isLoading: true,
      clearError: true,
    );

    final result = await ref.read(searchVehiclesUseCaseProvider)(
          brand: state.selectedBrand,
          condition: state.selectedCondition,
          model: state.searchModel,
          page: 0,
        );

    switch (result) {
      case Success<PaginatedResponse<Vehicle>>(:final value):
        state = state.copyWith(
          vehicles: value.content,
          currentPage: value.pageNumber,
          hasMore: !value.isLast,
          isLoading: false,
        );
      case Err<PaginatedResponse<Vehicle>>(:final failure):
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);

    final nextPage = state.currentPage + 1;
    final result = await ref.read(searchVehiclesUseCaseProvider)(
          brand: state.selectedBrand,
          condition: state.selectedCondition,
          model: state.searchModel,
          page: nextPage,
        );

    switch (result) {
      case Success<PaginatedResponse<Vehicle>>(:final value):
        state = state.copyWith(
          vehicles: [...state.vehicles, ...value.content],
          currentPage: value.pageNumber,
          hasMore: !value.isLast,
          isLoadingMore: false,
        );
      case Err<PaginatedResponse<Vehicle>>(:final failure):
        state = state.copyWith(
          isLoadingMore: false,
          errorMessage: failure.message,
        );
    }
  }

  /// Toggles a vehicle in the 2-3 vehicle comparison tray.
  String? toggleComparison(String vehicleId) {
    final current = List<String>.from(state.comparisonIds);
    if (current.contains(vehicleId)) {
      current.remove(vehicleId);
      state = state.copyWith(comparisonIds: current);
      return null;
    }
    if (current.length >= 3) {
      return 'You can compare up to 3 vehicles at once.';
    }
    current.add(vehicleId);
    state = state.copyWith(comparisonIds: current);
    return null;
  }

  void clearComparison() {
    state = state.copyWith(comparisonIds: const []);
  }

  Result<VehicleComparison> buildComparison() {
    return ref.read(compareVehiclesUseCaseProvider)(
      state.selectedComparisonVehicles,
    );
  }
}

/// Fetches a vehicle's details and its public 3-year depreciation summary.
final vehicleDetailProvider = FutureProvider.family<
    ({Vehicle vehicle, VehicleDepreciationSummary? depreciation}),
    String>((ref, vehicleId) async {
  final vehicleResult = await ref.read(getVehicleDetailsUseCaseProvider)(
    vehicleId,
  );

  switch (vehicleResult) {
    case Err<Vehicle>(:final failure):
      throw StateError(failure.message);
    case Success<Vehicle>(value: final vehicle):
      final depResult = await ref.read(getPublicVehicleDepreciationUseCaseProvider)(
        vehicleId,
      );
      final depreciation = switch (depResult) {
        Success<VehicleDepreciationSummary>(:final value) => value,
        Err<VehicleDepreciationSummary>() => null,
      };
      return (vehicle: vehicle, depreciation: depreciation);
  }
});
