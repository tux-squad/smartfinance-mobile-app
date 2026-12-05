import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/api_client.dart';
import '../../../catalog/infrastructure/dtos/vehicle_dto.dart';
import '../dtos/consultation_dtos.dart';

/// Remote REST datasource for AI financial consultations.
class ConsultationsRemoteDataSource {
  const ConsultationsRemoteDataSource({required this._apiClient});

  final ApiClient _apiClient;

  Future<Result<AiConsultationDto>> askConsultation(
    AskAiConsultationRequestDto request,
  ) {
    return _apiClient.post(
      '/api/v1/ai/consultations',
      body: request.toJson(),
      parser: (json) =>
          AiConsultationDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<List<AiConsultationDto>>> getHistory() {
    return _apiClient.get(
      '/api/v1/ai/consultations/history',
      parser: (json) => (json as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(AiConsultationDto.fromJson)
          .toList(),
    );
  }

  Future<Result<List<VehicleDto>>> getRecommendedVehicles() {
    return _apiClient.get(
      '/api/v1/ai/consultations/recommendations',
      parser: (json) => (json as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(VehicleDto.fromJson)
          .toList(),
    );
  }
}
