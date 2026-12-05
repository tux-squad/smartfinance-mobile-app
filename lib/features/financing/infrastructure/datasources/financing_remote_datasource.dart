import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/api_client.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../dtos/financing_dtos.dart';

/// Remote REST datasource for the Financing Bounded Context.
class FinancingRemoteDataSource {
  const FinancingRemoteDataSource({required this._apiClient});

  final ApiClient _apiClient;

  Future<Result<InstallmentEstimateDto>> estimateInstallment({
    required double vehiclePriceAmount,
    required String currency,
    required double downPaymentPercentage,
    required int loanTermMonths,
    double? annualEffectiveRate,
  }) {
    return _apiClient.post(
      '/api/v1/simulations/estimate',
      authenticated: false,
      body: {
        'vehiclePriceAmount': vehiclePriceAmount,
        'currency': currency,
        'downPaymentPercentage': downPaymentPercentage,
        'loanTermMonths': loanTermMonths,
        'annualEffectiveRate': ?annualEffectiveRate,
      },
      parser: (json) =>
          InstallmentEstimateDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<CreditSimulationDto>> createSimulation(
    CreateSimulationRequestDto request,
  ) {
    return _apiClient.post(
      '/api/v1/simulations',
      body: request.toJson(),
      parser: (json) =>
          CreditSimulationDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<PaginatedResponse<CreditSimulationDto>>> getSimulations({
    int page = 0,
    int size = 10,
  }) {
    return _apiClient.get(
      '/api/v1/simulations',
      queryParameters: {
        'page': page.toString(),
        'size': size.toString(),
      },
      parser: (json) => PaginatedResponse.fromJson(
        json as Map<String, dynamic>,
        CreditSimulationDto.fromJson,
      ),
    );
  }

  Future<Result<CreditSimulationDto>> getSimulationById(String id) {
    return _apiClient.get(
      '/api/v1/simulations/$id',
      parser: (json) =>
          CreditSimulationDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<List<MultiBankOfferDto>>> getMultiBankOffers(
    String simulationId,
  ) {
    return _apiClient.get(
      '/api/v1/simulations/$simulationId/multi-bank-offers',
      parser: (json) => (json as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(MultiBankOfferDto.fromJson)
          .toList(),
    );
  }

  Future<Result<CreditApplicationDto>> applyFromSimulation(
    String simulationId, {
    String? financialEntityId,
    bool? sandbox,
  }) {
    final hasBody = financialEntityId != null || sandbox != null;
    return _apiClient.post(
      '/api/v1/simulations/$simulationId/apply',
      body: hasBody
          ? {
              'financialEntityId': ?financialEntityId,
              'sandbox': ?sandbox,
            }
          : null,
      parser: (json) =>
          CreditApplicationDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<bool>> updateContactConsent({
    required String simulationId,
    required bool consent,
  }) {
    return _apiClient.patch(
      '/api/v1/simulations/$simulationId/contact-consent',
      queryParameters: {'consent': consent.toString()},
      parser: (json) =>
          (json as Map<String, dynamic>)['contactConsent'] as bool? ?? consent,
    );
  }

  Future<Result<void>> deleteSimulation(String id) {
    return _apiClient.delete('/api/v1/simulations/$id');
  }

  Future<Result<CreditApplicationDto>> submitCreditApplication(
    CreateCreditApplicationRequestDto request,
  ) {
    return _apiClient.post(
      '/api/v1/credit-applications',
      body: request.toJson(),
      parser: (json) =>
          CreditApplicationDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<List<CreditApplicationDto>>> getMyCreditApplications() {
    return _apiClient.get(
      '/api/v1/credit-applications/me',
      parser: (json) => (json as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(CreditApplicationDto.fromJson)
          .toList(),
    );
  }

  Future<Result<CreditApplicationDto>> getCreditApplicationById(String id) {
    return _apiClient.get(
      '/api/v1/credit-applications/$id',
      parser: (json) =>
          CreditApplicationDto.fromJson(json as Map<String, dynamic>),
    );
  }
}
