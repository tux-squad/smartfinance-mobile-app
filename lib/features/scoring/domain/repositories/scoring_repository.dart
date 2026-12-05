import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../entities/scoring_entities.dart';

/// Repository contract for credit score pre-evaluation and formal scoring.
abstract interface class ScoringRepository {
  Future<Result<CreditScorePreEvaluation>> getPreloadedPreEvaluation();

  Future<Result<CreditScorePreEvaluation>> runCustomPreEvaluation(
    PreEvaluateCommand command,
  );

  Future<Result<CreditScore>> evaluateCreditScore(
    EvaluateCreditScoreCommand command,
  );

  Future<Result<PaginatedResponse<CreditScore>>> getCreditScores({
    int page = 0,
    int size = 10,
  });

  Future<Result<CreditScore>> getCreditScoreById(String id);

  Future<Result<List<CreditScore>>> getCreditScoresByProfile(
    String profileId,
  );

  Future<Result<void>> deleteCreditScore(String id);
}
