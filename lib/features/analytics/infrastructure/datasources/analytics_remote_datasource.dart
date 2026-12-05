import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/api_client.dart';
import '../dtos/analytics_dtos.dart';

/// Remote REST datasource for FX rates and mobile experimentation.
class AnalyticsRemoteDataSource {
  const AnalyticsRemoteDataSource({required this._apiClient});

  final ApiClient _apiClient;

  Future<Result<ExchangeRateDto>> getExchangeRate() {
    return _apiClient.get(
      '/api/v1/exchange-rate',
      authenticated: false,
      parser: (json) => ExchangeRateDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<ExperimentAssignmentDto>> assignExperimentVariant({
    required String participantId,
    required String experimentCode,
  }) {
    return _apiClient.post(
      '/api/v1/experiments/assignments',
      authenticated: false,
      body: {
        'participantId': participantId,
        'experimentCode': experimentCode,
      },
      parser: (json) =>
          ExperimentAssignmentDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<String>> ingestExperimentEvent(
    IngestExperimentEventRequestDto request,
  ) {
    return _apiClient.post(
      '/api/v1/experiments/events',
      authenticated: false,
      body: request.toJson(),
      parser: (json) =>
          (json as Map<String, dynamic>)['eventId'] as String? ??
          request.command.eventId,
    );
  }
}
