import '../../../../core/domain/events/domain_event.dart';

/// Published when a buyer schedules a test drive.
final class TestDriveScheduledEvent extends DomainEvent {
  TestDriveScheduledEvent({
    required this.testDriveId,
    required this.vehicleId,
    required this.dealershipId,
    required this.scheduledDateTime,
    super.eventId,
    super.occurredAt,
  });

  final String testDriveId;
  final String vehicleId;
  final String dealershipId;
  final DateTime scheduledDateTime;

  @override
  List<Object?> get props => [
        ...super.props,
        testDriveId,
        vehicleId,
        dealershipId,
        scheduledDateTime,
      ];
}

/// Published when a buyer cancels or deletes a test drive booking.
final class TestDriveCancelledEvent extends DomainEvent {
  TestDriveCancelledEvent({
    required this.testDriveId,
    super.eventId,
    super.occurredAt,
  });

  final String testDriveId;

  @override
  List<Object?> get props => [...super.props, testDriveId];
}

/// Published when a buyer submits a dealership prospect inquiry.
final class ProspectSubmittedEvent extends DomainEvent {
  ProspectSubmittedEvent({
    required this.prospectId,
    required this.interestedVehicleId,
    super.eventId,
    super.occurredAt,
  });

  final String prospectId;
  final String interestedVehicleId;

  @override
  List<Object?> get props => [
        ...super.props,
        prospectId,
        interestedVehicleId,
      ];
}
