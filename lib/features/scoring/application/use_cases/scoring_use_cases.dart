import '../../../../core/domain/events/domain_event.dart';
import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../domain/entities/scoring_entities.dart';
import '../../domain/events/scoring_domain_events.dart';
import '../../domain/repositories/scoring_repository.dart';

/// Fetches a credit pre-evaluation preloaded from the buyer's profile.
class GetPreloadedPreEvaluationUseCase {
  const GetPreloadedPreEvaluationUseCase({
    required this._repository,
    required this._eventBus,
  });

  final ScoringRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<CreditScorePreEvaluation>> call() async {
    final result = await _repository.getPreloadedPreEvaluation();
    if (result case Success<CreditScorePreEvaluation>(value: final eval)) {
      _eventBus.publish(
        PreEvaluationCompletedEvent(
          numericScore: eval.numericScore,
          riskTier: eval.riskTier,
          overIndebted: eval.overIndebted,
        ),
      );
    }
    return result;
  }
}

/// Runs a custom credit pre-evaluation with optional overrides.
class RunCustomPreEvaluationUseCase {
  const RunCustomPreEvaluationUseCase({
    required this._repository,
    required this._eventBus,
  });

  final ScoringRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<CreditScorePreEvaluation>> call(
    PreEvaluateCommand command,
  ) async {
    if (command.monthlyIncomeAmount != null &&
        command.monthlyIncomeAmount! < 0.01) {
      return const Err(
        ValidationFailure(message: 'Monthly income must be at least 0.01.'),
      );
    }
    if (command.monthlyDebtsAmount != null && command.monthlyDebtsAmount! < 0) {
      return const Err(
        ValidationFailure(message: 'Monthly debts cannot be negative.'),
      );
    }
    if (command.currency != null && command.currency!.trim().length != 3) {
      return const Err(
        ValidationFailure(message: 'Currency must be a 3-letter ISO code.'),
      );
    }
    if (command.termMonths != null &&
        (command.termMonths! < 1 || command.termMonths! > 120)) {
      return const Err(
        ValidationFailure(message: 'Term months must be between 1 and 120.'),
      );
    }
    if (command.annualEffectiveRate != null &&
        (command.annualEffectiveRate! < 0 ||
            command.annualEffectiveRate! > 100)) {
      return const Err(
        ValidationFailure(
          message: 'Annual effective rate must be between 0 and 100%.',
        ),
      );
    }

    final result = await _repository.runCustomPreEvaluation(command);
    if (result case Success<CreditScorePreEvaluation>(value: final eval)) {
      _eventBus.publish(
        PreEvaluationCompletedEvent(
          numericScore: eval.numericScore,
          riskTier: eval.riskTier,
          overIndebted: eval.overIndebted,
        ),
      );
    }
    return result;
  }
}

/// Evaluates a formal credit score linked to a buyer profile and simulation.
class EvaluateCreditScoreUseCase {
  const EvaluateCreditScoreUseCase({
    required this._repository,
    required this._eventBus,
  });

  final ScoringRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<CreditScore>> call(EvaluateCreditScoreCommand command) async {
    if (command.profileId.trim().isEmpty ||
        command.simulationId.trim().isEmpty) {
      return const Err(
        ValidationFailure(
          message: 'Profile ID and Simulation ID are required.',
        ),
      );
    }
    if (command.monthlyIncomeAmount < 0.01 ||
        command.projectedMonthlyInstallmentAmount < 0.01) {
      return const Err(
        ValidationFailure(
          message: 'Income and projected installment must be at least 0.01.',
        ),
      );
    }
    if (command.currency.trim().length != 3) {
      return const Err(
        ValidationFailure(message: 'Currency must be a 3-letter ISO code.'),
      );
    }

    final result = await _repository.evaluateCreditScore(command);
    if (result case Success<CreditScore>(value: final score)) {
      _eventBus.publish(
        CreditScoreEvaluatedEvent(
          creditScoreId: score.id,
          profileId: score.profileId,
          simulationId: score.simulationId,
          riskTier: score.riskTier,
        ),
      );
    }
    return result;
  }
}

/// Lists formal credit scores belonging to the authenticated buyer.
class GetCreditScoresUseCase {
  const GetCreditScoresUseCase({required this._repository});

  final ScoringRepository _repository;

  Future<Result<PaginatedResponse<CreditScore>>> call({
    int page = 0,
    int size = 10,
  }) {
    if (page < 0 || size < 1 || size > 50) {
      return Future.value(
        const Err(ValidationFailure(message: 'Invalid pagination parameters.')),
      );
    }
    return _repository.getCreditScores(page: page, size: size);
  }
}

/// Fetches a single credit score by ID.
class GetCreditScoreDetailsUseCase {
  const GetCreditScoreDetailsUseCase({required this._repository});

  final ScoringRepository _repository;

  Future<Result<CreditScore>> call(String id) {
    final trimmed = id.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Credit score ID is required.')),
      );
    }
    return _repository.getCreditScoreById(trimmed);
  }
}

/// Lists all credit scores for a given buyer profile.
class GetProfileCreditScoresUseCase {
  const GetProfileCreditScoresUseCase({required this._repository});

  final ScoringRepository _repository;

  Future<Result<List<CreditScore>>> call(String profileId) {
    final trimmed = profileId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Profile ID is required.')),
      );
    }
    return _repository.getCreditScoresByProfile(trimmed);
  }
}

/// Deletes a formal credit score evaluation.
class DeleteCreditScoreUseCase {
  const DeleteCreditScoreUseCase({required this._repository});

  final ScoringRepository _repository;

  Future<Result<void>> call(String id) {
    final trimmed = id.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Credit score ID is required.')),
      );
    }
    return _repository.deleteCreditScore(trimmed);
  }
}
