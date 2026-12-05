import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../entities/vehicle.dart';
import '../value_objects/catalog_value_objects.dart';

/// Repository contract for public vehicle catalog exploration.
abstract interface class CatalogRepository {
  Future<Result<List<String>>> getBrands();

  Future<Result<PaginatedResponse<Vehicle>>> getVehicles(VehicleFilter filter);

  Future<Result<Vehicle>> getVehicleById(String vehicleId);
}
