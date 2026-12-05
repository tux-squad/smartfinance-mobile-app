import 'package:equatable/equatable.dart';

/// Live USD to PEN exchange rate from SUNAT / fallback providers.
class ExchangeRate extends Equatable {
  const ExchangeRate({
    required this.baseCurrency,
    required this.targetCurrency,
    required this.buyRate,
    required this.sellRate,
    required this.effectiveRate,
    required this.source,
    required this.date,
    required this.fetchedAt,
  });

  final String baseCurrency;
  final String targetCurrency;
  final double buyRate;
  final double sellRate;
  final double effectiveRate;
  final String source;
  final String date;
  final DateTime fetchedAt;

  @override
  List<Object?> get props => [
        baseCurrency,
        targetCurrency,
        buyRate,
        sellRate,
        effectiveRate,
        source,
        date,
        fetchedAt,
      ];
}

/// Sticky A/B experiment variant assignment for a mobile participant.
class ExperimentAssignment extends Equatable {
  const ExperimentAssignment({
    required this.id,
    required this.participantId,
    required this.experimentCode,
    required this.variant,
    required this.assignedAt,
  });

  final String id;
  final String participantId;
  final String experimentCode;
  final String variant;
  final DateTime assignedAt;

  @override
  List<Object?> get props => [
        id,
        participantId,
        experimentCode,
        variant,
        assignedAt,
      ];
}

/// Command to ingest an idempotent mobile experiment telemetry event.
class IngestExperimentEventCommand extends Equatable {
  const IngestExperimentEventCommand({
    required this.eventId,
    required this.experimentCode,
    required this.variant,
    required this.participantId,
    required this.eventName,
    this.metadata,
    this.occurredAt,
  });

  final String eventId;
  final String experimentCode;
  final String variant;
  final String participantId;
  final String eventName;
  final Map<String, String>? metadata;
  final DateTime? occurredAt;

  @override
  List<Object?> get props => [
        eventId,
        experimentCode,
        variant,
        participantId,
        eventName,
        metadata,
        occurredAt,
      ];
}
