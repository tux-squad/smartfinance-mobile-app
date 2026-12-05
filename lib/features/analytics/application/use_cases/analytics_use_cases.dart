import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../domain/entities/analytics_entities.dart';
import '../../domain/repositories/analytics_repository.dart';

/// Fetches the live USD to PEN exchange rate.
class GetExchangeRateUseCase {
  const GetExchangeRateUseCase({required this._repository});

  final AnalyticsRepository _repository;

  Future<Result<ExchangeRate>> call() => _repository.getExchangeRate();
}

/// Assigns or retrieves a sticky A/B experiment variant for a participant.
class AssignExperimentVariantUseCase {
  const AssignExperimentVariantUseCase({required this._repository});

  final AnalyticsRepository _repository;

  Future<Result<ExperimentAssignment>> call({
    required String participantId,
    required String experimentCode,
  }) {
    if (participantId.trim().isEmpty || experimentCode.trim().isEmpty) {
      return Future.value(
        const Err(
          ValidationFailure(
            message: 'Participant ID and experiment code are required.',
          ),
        ),
      );
    }
    return _repository.assignExperimentVariant(
      participantId: participantId.trim(),
      experimentCode: experimentCode.trim(),
    );
  }
}

/// Ingests an idempotent mobile experiment telemetry event.
class IngestExperimentEventUseCase {
  const IngestExperimentEventUseCase({required this._repository});

  final AnalyticsRepository _repository;

  Future<Result<String>> call(IngestExperimentEventCommand command) {
    if (command.eventId.trim().isEmpty ||
        command.experimentCode.trim().isEmpty ||
        command.variant.trim().isEmpty ||
        command.participantId.trim().isEmpty ||
        command.eventName.trim().isEmpty) {
      return Future.value(
        const Err(
          ValidationFailure(
            message: 'All experiment event identifiers are required.',
          ),
        ),
      );
    }
    return _repository.ingestExperimentEvent(command);
  }
}
