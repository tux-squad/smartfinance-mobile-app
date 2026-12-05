import '../../../../core/domain/events/domain_event.dart';
import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/events/iam_domain_events.dart';
import '../../domain/repositories/iam_repository.dart';
import '../../domain/value_objects/iam_value_objects.dart';

/// Authenticates a buyer with email and password and publishes session events.
class SignInUseCase {
  const SignInUseCase({
    required IamRepository repository,
    required DomainEventBus eventBus,
  })  : _repository = repository,
        _eventBus = eventBus;

  final IamRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<AuthSession>> call({
    required String email,
    required String password,
  }) async {
    final emailResult = EmailAddress.create(email);
    if (emailResult case Err<EmailAddress>(:final failure)) {
      return Err(failure);
    }
    final passwordResult = Password.create(password);
    if (passwordResult case Err<Password>(:final failure)) {
      return Err(failure);
    }

    final validEmail = (emailResult as Success<EmailAddress>).value;
    final validPassword = (passwordResult as Success<Password>).value;

    final result = await _repository.signIn(
      username: validEmail,
      password: validPassword,
    );

    if (result case Success<AuthSession>(value: final session)) {
      _eventBus.publish(
        UserAuthenticatedEvent(
          userId: session.userId,
          username: session.username,
          roles: session.roles,
        ),
      );
    }

    return result;
  }
}

/// Authenticates a buyer using a Google OAuth2 ID token.
class SignInWithGoogleUseCase {
  const SignInWithGoogleUseCase({
    required IamRepository repository,
    required DomainEventBus eventBus,
  })  : _repository = repository,
        _eventBus = eventBus;

  final IamRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<AuthSession>> call(String idToken) async {
    final trimmed = idToken.trim();
    if (trimmed.isEmpty) {
      return const Err(
        ValidationFailure(message: 'Google ID token is required.'),
      );
    }

    final result = await _repository.signInWithGoogle(trimmed);
    if (result case Success<AuthSession>(value: final session)) {
      _eventBus.publish(
        UserAuthenticatedEvent(
          userId: session.userId,
          username: session.username,
          roles: session.roles,
        ),
      );
    }

    return result;
  }
}

/// Refreshes an expired JWT access token using a stored refresh token.
class RefreshSessionUseCase {
  const RefreshSessionUseCase({required IamRepository repository})
      : _repository = repository;

  final IamRepository _repository;

  Future<Result<AuthSession>> call(String refreshToken) {
    final trimmed = refreshToken.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(UnauthorizedFailure(message: 'Refresh token is missing.')),
      );
    }
    return _repository.refreshSession(trimmed);
  }
}

/// Revokes the active JWT session and broadcasts [UserSignedOutEvent].
class SignOutUseCase {
  const SignOutUseCase({
    required IamRepository repository,
    required DomainEventBus eventBus,
  })  : _repository = repository,
        _eventBus = eventBus;

  final IamRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<void>> call() async {
    final result = await _repository.signOut();
    if (result.isSuccess) {
      _eventBus.publish(UserSignedOutEvent());
    }
    return result;
  }
}
