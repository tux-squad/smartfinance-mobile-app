import '../../../../core/domain/events/domain_event.dart';

/// Published whenever a buyer establishes an authenticated session.
final class UserAuthenticatedEvent extends DomainEvent {
  UserAuthenticatedEvent({
    required this.userId,
    required this.username,
    required this.roles,
    super.eventId,
    super.occurredAt,
  });

  final int userId;
  final String username;
  final List<String> roles;

  @override
  List<Object?> get props => [...super.props, userId, username, roles];
}

/// Published when a buyer completes atomic onboarding registration.
final class BuyerOnboardedEvent extends DomainEvent {
  BuyerOnboardedEvent({
    required this.userId,
    required this.username,
    super.eventId,
    super.occurredAt,
  });

  final int userId;
  final String username;

  @override
  List<Object?> get props => [...super.props, userId, username];
}

/// Published when the active user signs out and local session state must clear.
final class UserSignedOutEvent extends DomainEvent {
  UserSignedOutEvent({super.eventId, super.occurredAt});
}
