import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../domain/entities/scoring_entities.dart';
import '../../domain/repositories/scoring_repository.dart';
import '../datasources/scoring_remote_datasource.dart';
import '../dtos/scoring_dtos.dart';

/// Concrete implementation of [ScoringRepository].
class ScoringRepositoryImpl implements ScoringRepository {
  const ScoringRepositoryImpl({required this._remoteDataSource});

  final ScoringRemoteDataSource _remoteDataSource;

  @override
  Future<Result<CreditScorePreEvaluation>> getPreloadedPreEvaluation() async {
    final result = await _remoteDataSource.getPreloadedPreEvaluation();
    return switch (result) {
      Success<PreEvaluationDto>(:final value) => Success(value.toDomain()),
      Err<PreEvaluationDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<CreditScorePreEvaluation>> runCustomPreEvaluation(
    PreEvaluateCommand command,
  ) async {
    final result = await _remoteDataSource.runCustomPreEvaluation(
      PreEvaluateRequestDto(command),
    );
    return switch (result) {
      Success<PreEvaluationDto>(:final value) => Success(value.toDomain()),
      Err<PreEvaluationDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<CreditScore>> evaluateCreditScore(
    EvaluateCreditScoreCommand command,
  ) async {
    final result = await _remoteDataSource.evaluateCreditScore(
      EvaluateCreditScoreRequestDto(command),
    );
    return switch (result) {
      Success<CreditScoreDto>(:final value) => Success(value.toDomain()),
      Err<CreditScoreDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<PaginatedResponse<CreditScore>>> getCreditScores({
    int page = 0,
    int size = 10,
  }) async {
    final result = await _remoteDataSource.getCreditScores(
      page: page,
      size: size,
    );
    return switch (result) {
      Success<PaginatedResponse<CreditScoreDto>>(:final value) => Success(
          PaginatedResponse<CreditScore>(
            content: value.content.map((dto) => dto.toDomain()).toList(),
            pageNumber: value.pageNumber,
            pageSize: value.pageSize,
            totalElements: value.totalElements,
            totalPages: value.totalPages,
            isFirst: value.isFirst,
            isLast: value.isLast,
          ),
        ),
      Err<PaginatedResponse<CreditScoreDto>>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<CreditScore>> getCreditScoreById(String id) async {
    final result = await _remoteDataSource.getCreditScoreById(id);
    return switch (result) {
      Success<CreditScoreDto>(:final value) => Success(value.toDomain()),
      Err<CreditScoreDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<List<CreditScore>>> getCreditScoresByProfile(
    String profileId,
  ) async {
    final result = await _remoteDataSource.getCreditScoresByProfile(profileId);
    return switch (result) {
      Success<List<CreditScoreDto>>(:final value) =>
        Success(value.map((dto) => dto.toDomain()).toList()),
      Err<List<CreditScoreDto>>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<void>> deleteCreditScore(String id) =>
      _remoteDataSource.deleteCreditScore(id);
}
