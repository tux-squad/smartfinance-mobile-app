import '../../../../core/domain/result/result.dart';
import '../../domain/entities/analytics_entities.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../datasources/analytics_remote_datasource.dart';
import '../dtos/analytics_dtos.dart';

/// Concrete implementation of [AnalyticsRepository].
class AnalyticsRepositoryImpl implements AnalyticsRepository {
  const AnalyticsRepositoryImpl({required this._remoteDataSource});

  final AnalyticsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<ExchangeRate>> getExchangeRate() async {
    final result = await _remoteDataSource.getExchangeRate();
    return switch (result) {
      Success<ExchangeRateDto>(:final value) => Success(value.toDomain()),
      Err<ExchangeRateDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<ExperimentAssignment>> assignExperimentVariant({
    required String participantId,
    required String experimentCode,
  }) async {
    final result = await _remoteDataSource.assignExperimentVariant(
      participantId: participantId,
      experimentCode: experimentCode,
    );
    return switch (result) {
      Success<ExperimentAssignmentDto>(:final value) =>
        Success(value.toDomain()),
      Err<ExperimentAssignmentDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<String>> ingestExperimentEvent(
    IngestExperimentEventCommand command,
  ) {
    return _remoteDataSource.ingestExperimentEvent(
      IngestExperimentEventRequestDto(command),
    );
  }
}
