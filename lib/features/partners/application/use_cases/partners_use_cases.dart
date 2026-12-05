import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../../catalog/domain/entities/vehicle.dart';
import '../../domain/entities/partner_entities.dart';
import '../../domain/repositories/partners_repository.dart';

/// Lists public dealerships with optional search query and pagination.
class GetDealershipsUseCase {
  const GetDealershipsUseCase({required this._repository});

  final PartnersRepository _repository;

  Future<Result<PaginatedResponse<Dealership>>> call({
    String? search,
    int page = 0,
    int size = 10,
  }) {
    if (page < 0) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Page index must be zero or positive.'),
        ),
      );
    }
    if (size < 1 || size > 50) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Page size must be between 1 and 50.'),
        ),
      );
    }
    final normalizedSearch =
        search?.trim().isEmpty == true ? null : search?.trim();
    return _repository.getDealerships(
      search: normalizedSearch,
      page: page,
      size: size,
    );
  }
}

/// Fetches a single dealership by ID.
class GetDealershipDetailsUseCase {
  const GetDealershipDetailsUseCase({required this._repository});

  final PartnersRepository _repository;

  Future<Result<Dealership>> call(String dealershipId) {
    final trimmed = dealershipId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Dealership ID is required.')),
      );
    }
    return _repository.getDealershipById(trimmed);
  }
}

/// Lists vehicles published by a specific dealership.
class GetDealershipVehiclesUseCase {
  const GetDealershipVehiclesUseCase({required this._repository});

  final PartnersRepository _repository;

  Future<Result<List<Vehicle>>> call(String dealershipId) {
    final trimmed = dealershipId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Dealership ID is required.')),
      );
    }
    return _repository.getDealershipVehicles(trimmed);
  }
}

/// Lists partner financial entities accessible to authenticated buyers.
class GetFinancialEntitiesUseCase {
  const GetFinancialEntitiesUseCase({required this._repository});

  final PartnersRepository _repository;

  Future<Result<List<FinancialEntity>>> call() =>
      _repository.getFinancialEntities();
}

/// Fetches a single partner financial entity by ID.
class GetFinancialEntityDetailsUseCase {
  const GetFinancialEntityDetailsUseCase({required this._repository});

  final PartnersRepository _repository;

  Future<Result<FinancialEntity>> call(String financialEntityId) {
    final trimmed = financialEntityId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Financial entity ID is required.'),
        ),
      );
    }
    return _repository.getFinancialEntityById(trimmed);
  }
}
