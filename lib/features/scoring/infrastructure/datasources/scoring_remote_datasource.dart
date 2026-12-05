import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/api_client.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../dtos/scoring_dtos.dart';

/// Remote REST datasource for the Scoring Bounded Context.
class ScoringRemoteDataSource {
  const ScoringRemoteDataSource({required this._apiClient});

  final ApiClient _apiClient;

  Future<Result<PreEvaluationDto>> getPreloadedPreEvaluation() {
    return _apiClient.get(
      '/api/v1/credit-scores/pre-evaluate',
      parser: (json) =>
          PreEvaluationDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<PreEvaluationDto>> runCustomPreEvaluation(
    PreEvaluateRequestDto request,
  ) {
    return _apiClient.post(
      '/api/v1/credit-scores/pre-evaluate',
      body: request.toJson(),
      parser: (json) =>
          PreEvaluationDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<CreditScoreDto>> evaluateCreditScore(
    EvaluateCreditScoreRequestDto request,
  ) {
    return _apiClient.post(
      '/api/v1/credit-scores',
      body: request.toJson(),
      parser: (json) => CreditScoreDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<PaginatedResponse<CreditScoreDto>>> getCreditScores({
    int page = 0,
    int size = 10,
  }) {
    return _apiClient.get(
      '/api/v1/credit-scores',
      queryParameters: {
        'page': page.toString(),
        'size': size.toString(),
      },
      parser: (json) => PaginatedResponse.fromJson(
        json as Map<String, dynamic>,
        CreditScoreDto.fromJson,
      ),
    );
  }

  Future<Result<CreditScoreDto>> getCreditScoreById(String id) {
    return _apiClient.get(
      '/api/v1/credit-scores/$id',
      parser: (json) => CreditScoreDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<List<CreditScoreDto>>> getCreditScoresByProfile(
    String profileId,
  ) {
    return _apiClient.get(
      '/api/v1/credit-scores/profile/$profileId',
      parser: (json) => (json as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(CreditScoreDto.fromJson)
          .toList(),
    );
  }

  Future<Result<void>> deleteCreditScore(String id) {
    return _apiClient.delete('/api/v1/credit-scores/$id');
  }
}
