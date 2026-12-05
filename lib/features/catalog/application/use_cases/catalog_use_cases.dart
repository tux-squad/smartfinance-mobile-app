import '../../../../core/domain/events/domain_event.dart';
import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/events/catalog_domain_events.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/value_objects/catalog_value_objects.dart';

/// Retrieves all available vehicle brands in the public catalog.
class GetVehicleBrandsUseCase {
  const GetVehicleBrandsUseCase({required this._repository});

  final CatalogRepository _repository;

  Future<Result<List<String>>> call() => _repository.getBrands();
}

/// Searches public vehicles using validated filter and pagination parameters.
class SearchVehiclesUseCase {
  const SearchVehiclesUseCase({required this._repository});

  final CatalogRepository _repository;

  Future<Result<PaginatedResponse<Vehicle>>> call({
    String? brand,
    String? model,
    double? minPrice,
    double? maxPrice,
    int? minYear,
    int? maxYear,
    VehicleCondition? condition,
    int page = 0,
    int size = 10,
    String sort = 'createdAt,desc',
  }) {
    final filterResult = VehicleFilter.create(
      brand: brand,
      model: model,
      minPrice: minPrice,
      maxPrice: maxPrice,
      minYear: minYear,
      maxYear: maxYear,
      condition: condition,
      page: page,
      size: size,
      sort: sort,
    );

    return switch (filterResult) {
      Err<VehicleFilter>(:final failure) => Future.value(Err(failure)),
      Success<VehicleFilter>(:final value) => _repository.getVehicles(value),
    };
  }
}

/// Fetches a single vehicle and publishes [VehicleViewedEvent].
class GetVehicleDetailsUseCase {
  const GetVehicleDetailsUseCase({
    required this._repository,
    required this._eventBus,
  });

  final CatalogRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<Vehicle>> call(String vehicleId) async {
    final trimmed = vehicleId.trim();
    if (trimmed.isEmpty) {
      return const Err(ValidationFailure(message: 'Vehicle ID is required.'));
    }

    final result = await _repository.getVehicleById(trimmed);
    if (result case Success<Vehicle>(value: final vehicle)) {
      _eventBus.publish(
        VehicleViewedEvent(
          vehicleId: vehicle.id,
          brand: vehicle.brand,
          model: vehicle.model,
        ),
      );
    }

    return result;
  }
}

/// Builds a side-by-side comparison of 2 to 3 distinct vehicles.
class CompareVehiclesUseCase {
  const CompareVehiclesUseCase({required this._eventBus});

  final DomainEventBus _eventBus;

  Result<VehicleComparison> call(List<Vehicle> vehicles) {
    if (vehicles.length < 2 || vehicles.length > 3) {
      return const Err(
        ValidationFailure(
          message: 'Select between 2 and 3 vehicles to compare.',
        ),
      );
    }

    final uniqueIds = vehicles.map((v) => v.id).toSet();
    if (uniqueIds.length != vehicles.length) {
      return const Err(
        ValidationFailure(message: 'Cannot compare duplicate vehicles.'),
      );
    }

    var lowestPrice = vehicles.first;
    var newestYear = vehicles.first;

    for (final vehicle in vehicles.skip(1)) {
      if (vehicle.priceAmount < lowestPrice.priceAmount) {
        lowestPrice = vehicle;
      }
      if (vehicle.manufactureYear > newestYear.manufactureYear) {
        newestYear = vehicle;
      }
    }

    _eventBus.publish(
      VehiclesComparedEvent(vehicleIds: vehicles.map((v) => v.id).toList()),
    );

    return Success(
      VehicleComparison(
        vehicles: List.unmodifiable(vehicles),
        lowestPriceVehicleId: lowestPrice.id,
        newestYearVehicleId: newestYear.id,
      ),
    );
  }
}
