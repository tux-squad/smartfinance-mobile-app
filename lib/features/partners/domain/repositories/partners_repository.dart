import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../../catalog/domain/entities/vehicle.dart';
import '../entities/partner_entities.dart';

/// Repository contract for browsing partner dealerships and banks.
abstract interface class PartnersRepository {
  Future<Result<PaginatedResponse<Dealership>>> getDealerships({
    String? search,
    int page = 0,
    int size = 10,
  });

  Future<Result<Dealership>> getDealershipById(String id);

  Future<Result<List<Vehicle>>> getDealershipVehicles(String dealershipId);

  Future<Result<List<FinancialEntity>>> getFinancialEntities();

  Future<Result<FinancialEntity>> getFinancialEntityById(String id);
}
