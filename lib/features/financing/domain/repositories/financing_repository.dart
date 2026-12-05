import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../entities/financing_entities.dart';

/// Repository contract for buyer simulations and credit applications.
abstract interface class FinancingRepository {
  Future<Result<InstallmentEstimate>> estimateInstallment({
    required double vehiclePriceAmount,
    required String currency,
    required double downPaymentPercentage,
    required int loanTermMonths,
    double? annualEffectiveRate,
  });

  Future<Result<CreditSimulation>> createSimulation(
    CreateSimulationCommand command,
  );

  Future<Result<PaginatedResponse<CreditSimulation>>> getSimulations({
    int page = 0,
    int size = 10,
  });

  Future<Result<CreditSimulation>> getSimulationById(String id);

  Future<Result<List<MultiBankOffer>>> getMultiBankOffers(String simulationId);

  Future<Result<CreditApplication>> applyFromSimulation(
    String simulationId, {
    String? financialEntityId,
    bool? sandbox,
  });

  Future<Result<bool>> updateContactConsent({
    required String simulationId,
    required bool consent,
  });

  Future<Result<void>> deleteSimulation(String id);

  Future<Result<CreditApplication>> submitCreditApplication(
    CreateCreditApplicationCommand command,
  );

  Future<Result<List<CreditApplication>>> getMyCreditApplications();

  Future<Result<CreditApplication>> getCreditApplicationById(String id);
}
