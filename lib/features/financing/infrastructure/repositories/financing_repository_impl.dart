import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../domain/entities/financing_entities.dart';
import '../../domain/repositories/financing_repository.dart';
import '../datasources/financing_remote_datasource.dart';
import '../dtos/financing_dtos.dart';

/// Concrete implementation of [FinancingRepository].
class FinancingRepositoryImpl implements FinancingRepository {
  const FinancingRepositoryImpl({required this._remoteDataSource});

  final FinancingRemoteDataSource _remoteDataSource;

  @override
  Future<Result<InstallmentEstimate>> estimateInstallment({
    required double vehiclePriceAmount,
    required String currency,
    required double downPaymentPercentage,
    required int loanTermMonths,
    double? annualEffectiveRate,
  }) async {
    final result = await _remoteDataSource.estimateInstallment(
      vehiclePriceAmount: vehiclePriceAmount,
      currency: currency,
      downPaymentPercentage: downPaymentPercentage,
      loanTermMonths: loanTermMonths,
      annualEffectiveRate: annualEffectiveRate,
    );
    return switch (result) {
      Success<InstallmentEstimateDto>(:final value) =>
        Success(value.toDomain()),
      Err<InstallmentEstimateDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<CreditSimulation>> createSimulation(
    CreateSimulationCommand command,
  ) async {
    final result = await _remoteDataSource.createSimulation(
      CreateSimulationRequestDto(command),
    );
    return switch (result) {
      Success<CreditSimulationDto>(:final value) => Success(value.toDomain()),
      Err<CreditSimulationDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<PaginatedResponse<CreditSimulation>>> getSimulations({
    int page = 0,
    int size = 10,
  }) async {
    final result = await _remoteDataSource.getSimulations(
      page: page,
      size: size,
    );
    return switch (result) {
      Success<PaginatedResponse<CreditSimulationDto>>(:final value) => Success(
          PaginatedResponse<CreditSimulation>(
            content: value.content.map((dto) => dto.toDomain()).toList(),
            pageNumber: value.pageNumber,
            pageSize: value.pageSize,
            totalElements: value.totalElements,
            totalPages: value.totalPages,
            isFirst: value.isFirst,
            isLast: value.isLast,
          ),
        ),
      Err<PaginatedResponse<CreditSimulationDto>>(:final failure) =>
        Err(failure),
    };
  }

  @override
  Future<Result<CreditSimulation>> getSimulationById(String id) async {
    final result = await _remoteDataSource.getSimulationById(id);
    return switch (result) {
      Success<CreditSimulationDto>(:final value) => Success(value.toDomain()),
      Err<CreditSimulationDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<List<MultiBankOffer>>> getMultiBankOffers(
    String simulationId,
  ) async {
    final result = await _remoteDataSource.getMultiBankOffers(simulationId);
    return switch (result) {
      Success<List<MultiBankOfferDto>>(:final value) =>
        Success(value.map((dto) => dto.toDomain()).toList()),
      Err<List<MultiBankOfferDto>>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<CreditApplication>> applyFromSimulation(
    String simulationId, {
    String? financialEntityId,
    bool? sandbox,
  }) async {
    final result = await _remoteDataSource.applyFromSimulation(
      simulationId,
      financialEntityId: financialEntityId,
      sandbox: sandbox,
    );
    return switch (result) {
      Success<CreditApplicationDto>(:final value) => Success(value.toDomain()),
      Err<CreditApplicationDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<bool>> updateContactConsent({
    required String simulationId,
    required bool consent,
  }) {
    return _remoteDataSource.updateContactConsent(
      simulationId: simulationId,
      consent: consent,
    );
  }

  @override
  Future<Result<void>> deleteSimulation(String id) =>
      _remoteDataSource.deleteSimulation(id);

  @override
  Future<Result<CreditApplication>> submitCreditApplication(
    CreateCreditApplicationCommand command,
  ) async {
    final result = await _remoteDataSource.submitCreditApplication(
      CreateCreditApplicationRequestDto(command),
    );
    return switch (result) {
      Success<CreditApplicationDto>(:final value) => Success(value.toDomain()),
      Err<CreditApplicationDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<List<CreditApplication>>> getMyCreditApplications() async {
    final result = await _remoteDataSource.getMyCreditApplications();
    return switch (result) {
      Success<List<CreditApplicationDto>>(:final value) =>
        Success(value.map((dto) => dto.toDomain()).toList()),
      Err<List<CreditApplicationDto>>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<CreditApplication>> getCreditApplicationById(String id) async {
    final result = await _remoteDataSource.getCreditApplicationById(id);
    return switch (result) {
      Success<CreditApplicationDto>(:final value) => Success(value.toDomain()),
      Err<CreditApplicationDto>(:final failure) => Err(failure),
    };
  }
}
