import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/iam_repository.dart';
import '../../domain/value_objects/iam_value_objects.dart';

/// Requests a password recovery email for the given buyer username.
class RequestPasswordRecoveryUseCase {
  const RequestPasswordRecoveryUseCase({required IamRepository repository})
      : _repository = repository;

  final IamRepository _repository;

  Future<Result<String>> call(String email) {
    return switch (EmailAddress.create(email)) {
      Err<EmailAddress>(:final failure) => Future.value(Err(failure)),
      Success<EmailAddress>(:final value) =>
        _repository.requestPasswordRecovery(value),
    };
  }
}

/// Resets a buyer password using a recovery token and validated new password.
class ResetPasswordUseCase {
  const ResetPasswordUseCase({required IamRepository repository})
      : _repository = repository;

  final IamRepository _repository;

  Future<Result<String>> call({
    required String resetToken,
    required String newPassword,
  }) {
    final trimmedToken = resetToken.trim();
    if (trimmedToken.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Reset token is required.')),
      );
    }

    return switch (Password.create(newPassword)) {
      Err<Password>(:final failure) => Future.value(Err(failure)),
      Success<Password>(:final value) => _repository.resetPassword(
          resetToken: trimmedToken,
          newPassword: value,
        ),
    };
  }
}

/// Retrieves an IAM user account by numeric identifier.
class GetUserAccountUseCase {
  const GetUserAccountUseCase({required IamRepository repository})
      : _repository = repository;

  final IamRepository _repository;

  Future<Result<UserAccount>> call(int userId) {
    if (userId <= 0) {
      return Future.value(
        const Err(ValidationFailure(message: 'User ID must be positive.')),
      );
    }
    return _repository.getUserAccount(userId);
  }
}
