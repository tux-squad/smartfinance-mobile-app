import '../../../../core/domain/result/result.dart';
import '../entities/analytics_entities.dart';

/// Repository contract for live FX rates and mobile A/B experimentation.
abstract interface class AnalyticsRepository {
  Future<Result<ExchangeRate>> getExchangeRate();

  Future<Result<ExperimentAssignment>> assignExperimentVariant({
    required String participantId,
    required String experimentCode,
  });

  Future<Result<String>> ingestExperimentEvent(
    IngestExperimentEventCommand command,
  );
}
