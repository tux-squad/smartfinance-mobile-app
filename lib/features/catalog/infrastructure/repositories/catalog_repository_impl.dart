import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/value_objects/catalog_value_objects.dart';
import '../datasources/catalog_remote_datasource.dart';
import '../dtos/vehicle_dto.dart';

/// Concrete implementation of [CatalogRepository].
class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl({required this._remoteDataSource});

  final CatalogRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<String>>> getBrands() => _remoteDataSource.getBrands();

  @override
  Future<Result<PaginatedResponse<Vehicle>>> getVehicles(
    VehicleFilter filter,
  ) async {
    final result = await _remoteDataSource.getVehicles(filter);
    return switch (result) {
      Success<PaginatedResponse<VehicleDto>>(:final value) => Success(
          PaginatedResponse<Vehicle>(
            content: value.content.map((dto) => dto.toDomain()).toList(),
            pageNumber: value.pageNumber,
            pageSize: value.pageSize,
            totalElements: value.totalElements,
            totalPages: value.totalPages,
            isFirst: value.isFirst,
            isLast: value.isLast,
          ),
        ),
      Err<PaginatedResponse<VehicleDto>>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<Vehicle>> getVehicleById(String vehicleId) async {
    final result = await _remoteDataSource.getVehicleById(vehicleId);
    return switch (result) {
      Success<VehicleDto>(:final value) => Success(value.toDomain()),
      Err<VehicleDto>(:final failure) => Err(failure),
    };
  }
}
