import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/storage/token_storage.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/iam_repository.dart';
import '../../domain/value_objects/iam_value_objects.dart';
import '../datasources/iam_remote_datasource.dart';
import '../dtos/iam_dtos.dart';

/// Concrete implementation of [IamRepository] backed by REST and [TokenStorage].
class IamRepositoryImpl implements IamRepository {
  const IamRepositoryImpl({
    required IamRemoteDataSource remoteDataSource,
    required TokenStorage tokenStorage,
  })  : _remoteDataSource = remoteDataSource,
        _tokenStorage = tokenStorage;

  final IamRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<Result<EmailVerificationChallenge>> sendEmailVerification(
    EmailAddress email,
  ) async {
    final result = await _remoteDataSource.sendEmailVerification(email.value);
    return switch (result) {
      Success<EmailVerificationChallengeDto>(:final value) =>
        Success(value.toDomain()),
      Err<EmailVerificationChallengeDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<EmailVerificationResult>> verifyEmailOtp({
    required EmailAddress email,
    required OtpCode code,
  }) async {
    final result = await _remoteDataSource.verifyEmailOtp(
      email: email.value,
      code: code.value,
    );
    return switch (result) {
      Success<EmailVerificationResultDto>(:final value) =>
        Success(value.toDomain()),
      Err<EmailVerificationResultDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<AuthSession>> completeBuyerOnboarding(
    BuyerOnboardingCommand command,
  ) async {
    final result = await _remoteDataSource.completeBuyerOnboarding(
      CompleteBuyerOnboardingRequestDto(command),
    );
    return _persistSessionResult(result);
  }

  @override
  Future<Result<AuthSession>> signIn({
    required EmailAddress username,
    required Password password,
  }) async {
    final result = await _remoteDataSource.signIn(
      username: username.value,
      password: password.value,
    );
    return _persistSessionResult(result);
  }

  @override
  Future<Result<AuthSession>> refreshSession(String refreshToken) async {
    final result = await _remoteDataSource.refreshSession(refreshToken);
    return _persistSessionResult(result);
  }

  @override
  Future<Result<void>> signOut() async {
    final result = await _remoteDataSource.signOut();
    await _tokenStorage.clearTokens();
    return result;
  }

  @override
  Future<Result<String>> requestPasswordRecovery(EmailAddress username) {
    return _remoteDataSource.requestPasswordRecovery(username.value);
  }

  @override
  Future<Result<String>> resetPassword({
    required String resetToken,
    required Password newPassword,
  }) {
    return _remoteDataSource.resetPassword(
      resetToken: resetToken,
      newPassword: newPassword.value,
    );
  }

  @override
  Future<Result<AuthSession>> signInWithGoogle(String idToken) async {
    final result = await _remoteDataSource.signInWithGoogle(idToken);
    return _persistSessionResult(result);
  }

  @override
  Future<Result<PhoneVerificationResult>> verifyFirebasePhone(
    String firebaseIdToken,
  ) async {
    final result = await _remoteDataSource.verifyFirebasePhone(firebaseIdToken);
    return switch (result) {
      Success<PhoneVerificationResultDto>(:final value) =>
        Success(value.toDomain()),
      Err<PhoneVerificationResultDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<UserAccount>> getUserAccount(int userId) async {
    final result = await _remoteDataSource.getUserAccount(userId);
    return switch (result) {
      Success<UserAccountDto>(:final value) => Success(value.toDomain()),
      Err<UserAccountDto>(:final failure) => Err(failure),
    };
  }

  Future<Result<AuthSession>> _persistSessionResult(
    Result<AuthenticatedUserDto> result,
  ) async {
    switch (result) {
      case Success<AuthenticatedUserDto>(:final value):
        final session = value.toDomain();
        await _tokenStorage.saveTokens(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
        );
        return Success(session);
      case Err<AuthenticatedUserDto>(:final failure):
        return Err(failure);
    }
  }
}
