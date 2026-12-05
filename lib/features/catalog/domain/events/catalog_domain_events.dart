import '../../../../core/domain/events/domain_event.dart';

/// Published when a buyer opens a vehicle detail view.
final class VehicleViewedEvent extends DomainEvent {
  VehicleViewedEvent({
    required this.vehicleId,
    required this.brand,
    required this.model,
    super.eventId,
    super.occurredAt,
  });

  final String vehicleId;
  final String brand;
  final String model;

  @override
  List<Object?> get props => [...super.props, vehicleId, brand, model];
}

/// Published when a buyer compares 2 or more vehicles side by side.
final class VehiclesComparedEvent extends DomainEvent {
  VehiclesComparedEvent({
    required this.vehicleIds,
    super.eventId,
    super.occurredAt,
  });

  final List<String> vehicleIds;

  @override
  List<Object?> get props => [...super.props, vehicleIds];
}
