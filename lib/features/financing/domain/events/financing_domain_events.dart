import '../../../../core/domain/events/domain_event.dart';

/// Published when a buyer creates a new credit simulation.
final class SimulationCreatedEvent extends DomainEvent {
  SimulationCreatedEvent({
    required this.simulationId,
    required this.vehicleId,
    required this.financialEntityId,
    required this.financedAmount,
    required this.currency,
    super.eventId,
    super.occurredAt,
  });

  final String simulationId;
  final String vehicleId;
  final String financialEntityId;
  final double financedAmount;
  final String currency;

  @override
  List<Object?> get props => [
        ...super.props,
        simulationId,
        vehicleId,
        financialEntityId,
        financedAmount,
        currency,
      ];
}

/// Published when a buyer submits a credit application to a financial entity.
final class CreditApplicationSubmittedEvent extends DomainEvent {
  CreditApplicationSubmittedEvent({
    required this.applicationId,
    required this.vehicleId,
    required this.financialEntityId,
    this.simulationId,
    super.eventId,
    super.occurredAt,
  });

  final String applicationId;
  final String vehicleId;
  final String financialEntityId;
  final String? simulationId;

  @override
  List<Object?> get props => [
        ...super.props,
        applicationId,
        vehicleId,
        financialEntityId,
        simulationId,
      ];
}

/// Published when a buyer deletes a saved simulation.
final class SimulationDeletedEvent extends DomainEvent {
  SimulationDeletedEvent({
    required this.simulationId,
    super.eventId,
    super.occurredAt,
  });

  final String simulationId;

  @override
  List<Object?> get props => [...super.props, simulationId];
}
