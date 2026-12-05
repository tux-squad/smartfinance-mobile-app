import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../domain/entities/depreciation_entities.dart';
import '../../domain/repositories/projections_repository.dart';

/// Fetches the public 3-year depreciation summary for a vehicle.
class GetPublicVehicleDepreciationUseCase {
  const GetPublicVehicleDepreciationUseCase({required this._repository});

  final ProjectionsRepository _repository;

  Future<Result<VehicleDepreciationSummary>> call(String vehicleId) {
    final trimmed = vehicleId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Vehicle ID is required.')),
      );
    }
    return _repository.getPublicVehicleDepreciation(trimmed);
  }
}

/// Calculates and stores a depreciation projection tied to a simulation.
class CalculateDepreciationProjectionUseCase {
  const CalculateDepreciationProjectionUseCase({required this._repository});

  final ProjectionsRepository _repository;

  Future<Result<DepreciationProjection>> call(
    CalculateDepreciationCommand command,
  ) {
    if (command.vehicleId.trim().isEmpty ||
        command.simulationId.trim().isEmpty) {
      return Future.value(
        const Err(
          ValidationFailure(
            message: 'Vehicle ID and Simulation ID are required.',
          ),
        ),
      );
    }
    if (command.initialVehiclePriceAmount < 0.01) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Initial vehicle price must be >= 0.01.'),
        ),
      );
    }
    if (command.currency.trim().length != 3) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Currency must be a 3-letter ISO code.'),
        ),
      );
    }
    if (command.manufactureYear < 1900 || command.manufactureYear > 2100) {
      return Future.value(
        const Err(
          ValidationFailure(
            message: 'Manufacture year must be between 1900 and 2100.',
          ),
        ),
      );
    }
    if (command.balloonPaymentAmount < 0) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Balloon payment cannot be negative.'),
        ),
      );
    }
    return _repository.calculateProjection(command);
  }
}

/// Lists saved depreciation projections for the authenticated buyer.
class GetMyDepreciationProjectionsUseCase {
  const GetMyDepreciationProjectionsUseCase({required this._repository});

  final ProjectionsRepository _repository;

  Future<Result<PaginatedResponse<DepreciationProjection>>> call({
    int page = 0,
    int size = 10,
  }) {
    if (page < 0 || size < 1 || size > 50) {
      return Future.value(
        const Err(ValidationFailure(message: 'Invalid pagination parameters.')),
      );
    }
    return _repository.getMyProjections(page: page, size: size);
  }
}

/// Fetches a single depreciation projection by ID.
class GetDepreciationProjectionDetailsUseCase {
  const GetDepreciationProjectionDetailsUseCase({required this._repository});

  final ProjectionsRepository _repository;

  Future<Result<DepreciationProjection>> call(String id) {
    final trimmed = id.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Projection ID is required.')),
      );
    }
    return _repository.getProjectionById(trimmed);
  }
}

/// Deletes a saved depreciation projection.
class DeleteDepreciationProjectionUseCase {
  const DeleteDepreciationProjectionUseCase({required this._repository});

  final ProjectionsRepository _repository;

  Future<Result<void>> call(String id) {
    final trimmed = id.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Projection ID is required.')),
      );
    }
    return _repository.deleteProjection(trimmed);
  }
}
