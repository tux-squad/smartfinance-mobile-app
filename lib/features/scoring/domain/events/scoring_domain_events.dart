import '../../../../core/domain/events/domain_event.dart';
import '../entities/scoring_entities.dart';

/// Published when a buyer completes a credit pre-evaluation.
final class PreEvaluationCompletedEvent extends DomainEvent {
  PreEvaluationCompletedEvent({
    required this.numericScore,
    required this.riskTier,
    required this.overIndebted,
    super.eventId,
    super.occurredAt,
  });

  final int numericScore;
  final RiskTier riskTier;
  final bool overIndebted;

  @override
  List<Object?> get props => [
        ...super.props,
        numericScore,
        riskTier,
        overIndebted,
      ];
}

/// Published when a formal credit score evaluation is created for a simulation.
final class CreditScoreEvaluatedEvent extends DomainEvent {
  CreditScoreEvaluatedEvent({
    required this.creditScoreId,
    required this.profileId,
    required this.simulationId,
    required this.riskTier,
    super.eventId,
    super.occurredAt,
  });

  final String creditScoreId;
  final String profileId;
  final String simulationId;
  final RiskTier riskTier;

  @override
  List<Object?> get props => [
        ...super.props,
        creditScoreId,
        profileId,
        simulationId,
        riskTier,
      ];
}
