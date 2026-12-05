import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../../catalog/domain/entities/vehicle.dart';
import '../../../catalog/infrastructure/dtos/vehicle_dto.dart';
import '../../domain/entities/partner_entities.dart';
import '../../domain/repositories/partners_repository.dart';
import '../datasources/partners_remote_datasource.dart';
import '../dtos/partner_dtos.dart';

/// Concrete implementation of [PartnersRepository].
class PartnersRepositoryImpl implements PartnersRepository {
  const PartnersRepositoryImpl({required this._remoteDataSource});

  final PartnersRemoteDataSource _remoteDataSource;

  @override
  Future<Result<PaginatedResponse<Dealership>>> getDealerships({
    String? search,
    int page = 0,
    int size = 10,
  }) async {
    final result = await _remoteDataSource.getDealerships(
      search: search,
      page: page,
      size: size,
    );
    return switch (result) {
      Success<PaginatedResponse<DealershipDto>>(:final value) => Success(
          PaginatedResponse<Dealership>(
            content: value.content.map((dto) => dto.toDomain()).toList(),
            pageNumber: value.pageNumber,
            pageSize: value.pageSize,
            totalElements: value.totalElements,
            totalPages: value.totalPages,
            isFirst: value.isFirst,
            isLast: value.isLast,
          ),
        ),
      Err<PaginatedResponse<DealershipDto>>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<Dealership>> getDealershipById(String id) async {
    final result = await _remoteDataSource.getDealershipById(id);
    return switch (result) {
      Success<DealershipDto>(:final value) => Success(value.toDomain()),
      Err<DealershipDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<List<Vehicle>>> getDealershipVehicles(
    String dealershipId,
  ) async {
    final result = await _remoteDataSource.getDealershipVehicles(dealershipId);
    return switch (result) {
      Success<List<VehicleDto>>(:final value) =>
        Success(value.map((dto) => dto.toDomain()).toList()),
      Err<List<VehicleDto>>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<List<FinancialEntity>>> getFinancialEntities() async {
    final result = await _remoteDataSource.getFinancialEntities();
    return switch (result) {
      Success<List<FinancialEntityDto>>(:final value) =>
        Success(value.map((dto) => dto.toDomain()).toList()),
      Err<List<FinancialEntityDto>>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<FinancialEntity>> getFinancialEntityById(String id) async {
    final result = await _remoteDataSource.getFinancialEntityById(id);
    return switch (result) {
      Success<FinancialEntityDto>(:final value) => Success(value.toDomain()),
      Err<FinancialEntityDto>(:final failure) => Err(failure),
    };
  }
}
