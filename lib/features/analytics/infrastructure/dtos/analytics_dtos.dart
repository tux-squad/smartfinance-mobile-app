import '../../domain/entities/analytics_entities.dart';

/// DTO for `/api/v1/exchange-rate`.
class ExchangeRateDto {
  const ExchangeRateDto({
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
  final String fetchedAt;

  factory ExchangeRateDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'baseCurrency': String baseCurrency,
        'targetCurrency': String targetCurrency,
        'buyRate': num buyRate,
        'sellRate': num sellRate,
        'effectiveRate': num effectiveRate,
        'source': String source,
        'date': String date,
      } =>
        ExchangeRateDto(
          baseCurrency: baseCurrency,
          targetCurrency: targetCurrency,
          buyRate: buyRate.toDouble(),
          sellRate: sellRate.toDouble(),
          effectiveRate: effectiveRate.toDouble(),
          source: source,
          date: date,
          fetchedAt: json['fetchedAt'] as String? ??
              DateTime.now().toUtc().toIso8601String(),
        ),
      _ => throw const FormatException('Invalid ExchangeRate JSON'),
    };
  }

  ExchangeRate toDomain() => ExchangeRate(
        baseCurrency: baseCurrency,
        targetCurrency: targetCurrency,
        buyRate: buyRate,
        sellRate: sellRate,
        effectiveRate: effectiveRate,
        source: source,
        date: date,
        fetchedAt: DateTime.tryParse(fetchedAt) ?? DateTime.now().toUtc(),
      );
}

/// DTO for `ExperimentAssignmentResource`.
class ExperimentAssignmentDto {
  const ExperimentAssignmentDto({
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
  final String assignedAt;

  factory ExperimentAssignmentDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'participantId': String participantId,
        'experimentCode': String experimentCode,
        'variant': String variant,
      } =>
        ExperimentAssignmentDto(
          id: id,
          participantId: participantId,
          experimentCode: experimentCode,
          variant: variant,
          assignedAt: json['assignedAt'] as String? ??
              DateTime.now().toUtc().toIso8601String(),
        ),
      _ => throw const FormatException(
          'Invalid ExperimentAssignmentResource JSON',
        ),
    };
  }

  ExperimentAssignment toDomain() => ExperimentAssignment(
        id: id,
        participantId: participantId,
        experimentCode: experimentCode,
        variant: variant,
        assignedAt: DateTime.tryParse(assignedAt) ?? DateTime.now().toUtc(),
      );
}

/// Request DTO for `IngestExperimentEventResource` (`platform: MOBILE`).
class IngestExperimentEventRequestDto {
  const IngestExperimentEventRequestDto(this.command);

  final IngestExperimentEventCommand command;

  Map<String, dynamic> toJson() {
    final occurredAtIso = command.occurredAt?.toUtc().toIso8601String();
    return {
      'eventId': command.eventId,
      'experimentCode': command.experimentCode,
      'variant': command.variant,
      'participantId': command.participantId,
      'eventName': command.eventName,
      'platform': 'MOBILE',
      'metadata': ?command.metadata,
      'occurredAt': ?occurredAtIso,
    };
  }
}
