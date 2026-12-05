import '../../../../core/domain/events/domain_event.dart';

/// Published when a buyer profile is created.
final class ProfileCreatedEvent extends DomainEvent {
  ProfileCreatedEvent({
    required this.profileId,
    required this.userId,
    super.eventId,
    super.occurredAt,
  });

  final String profileId;
  final String userId;

  @override
  List<Object?> get props => [...super.props, profileId, userId];
}

/// Published when a buyer profile is updated (triggers scoring pre-eval refresh).
final class ProfileUpdatedEvent extends DomainEvent {
  ProfileUpdatedEvent({
    required this.profileId,
    required this.userId,
    required this.monthlyIncomeAmount,
    required this.monthlyIncomeCurrency,
    super.eventId,
    super.occurredAt,
  });

  final String profileId;
  final String userId;
  final double monthlyIncomeAmount;
  final String monthlyIncomeCurrency;

  @override
  List<Object?> get props => [
        ...super.props,
        profileId,
        userId,
        monthlyIncomeAmount,
        monthlyIncomeCurrency,
      ];
}

/// Published when a buyer profile is deleted.
final class ProfileDeletedEvent extends DomainEvent {
  ProfileDeletedEvent({
    required this.profileId,
    super.eventId,
    super.occurredAt,
  });

  final String profileId;

  @override
  List<Object?> get props => [...super.props, profileId];
}
