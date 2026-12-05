import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/api_client.dart';
import '../dtos/iam_dtos.dart';

/// Remote REST datasource for the IAM Bounded Context.
class IamRemoteDataSource {
  const IamRemoteDataSource({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<Result<EmailVerificationChallengeDto>> sendEmailVerification(
    String email,
  ) {
    return _apiClient.post(
      '/api/v1/auth/email-verification/send',
      authenticated: false,
      body: {'email': email},
      parser: (json) => EmailVerificationChallengeDto.fromJson(
        json as Map<String, dynamic>,
      ),
    );
  }

  Future<Result<EmailVerificationResultDto>> verifyEmailOtp({
    required String email,
    required String code,
  }) {
    return _apiClient.post(
      '/api/v1/auth/email-verification/verify',
      authenticated: false,
      body: {'email': email, 'code': code},
      parser: (json) => EmailVerificationResultDto.fromJson(
        json as Map<String, dynamic>,
      ),
    );
  }

  Future<Result<AuthenticatedUserDto>> completeBuyerOnboarding(
    CompleteBuyerOnboardingRequestDto request,
  ) {
    return _apiClient.post(
      '/api/v1/auth/onboarding/complete',
      authenticated: false,
      body: request.toJson(),
      parser: (json) => AuthenticatedUserDto.fromJson(
        json as Map<String, dynamic>,
      ),
    );
  }

  Future<Result<AuthenticatedUserDto>> signIn({
    required String username,
    required String password,
  }) {
    return _apiClient.post(
      '/api/v1/auth/sessions',
      authenticated: false,
      body: {'username': username, 'password': password},
      parser: (json) => AuthenticatedUserDto.fromJson(
        json as Map<String, dynamic>,
      ),
    );
  }

  Future<Result<AuthenticatedUserDto>> refreshSession(String refreshToken) {
    return _apiClient.post(
      '/api/v1/auth/tokens',
      authenticated: false,
      body: {'refreshToken': refreshToken},
      parser: (json) => AuthenticatedUserDto.fromJson(
        json as Map<String, dynamic>,
      ),
    );
  }

  Future<Result<void>> signOut() {
    return _apiClient.delete('/api/v1/auth/sessions/current');
  }

  Future<Result<String>> requestPasswordRecovery(String username) {
    return _apiClient.post(
      '/api/v1/auth/password-recoveries',
      authenticated: false,
      body: {'username': username},
      parser: (json) =>
          (json as Map<String, dynamic>)['message'] as String? ??
          'Password recovery email sent.',
    );
  }

  Future<Result<String>> resetPassword({
    required String resetToken,
    required String newPassword,
  }) {
    return _apiClient.post(
      '/api/v1/auth/password-resets',
      authenticated: false,
      body: {'resetToken': resetToken, 'newPassword': newPassword},
      parser: (json) =>
          (json as Map<String, dynamic>)['message'] as String? ??
          'Password has been reset.',
    );
  }

  Future<Result<AuthenticatedUserDto>> signInWithGoogle(String idToken) {
    return _apiClient.post(
      '/api/v1/auth/google',
      authenticated: false,
      body: {'idToken': idToken},
      parser: (json) => AuthenticatedUserDto.fromJson(
        json as Map<String, dynamic>,
      ),
    );
  }

  Future<Result<PhoneVerificationResultDto>> verifyFirebasePhone(
    String firebaseIdToken,
  ) {
    return _apiClient.post(
      '/api/v1/auth/phone-verification/firebase',
      authenticated: false,
      body: {'firebaseIdToken': firebaseIdToken},
      parser: (json) => PhoneVerificationResultDto.fromJson(
        json as Map<String, dynamic>,
      ),
    );
  }

  Future<Result<UserAccountDto>> getUserAccount(int userId) {
    return _apiClient.get(
      '/api/v1/users/$userId',
      parser: (json) => UserAccountDto.fromJson(
        json as Map<String, dynamic>,
      ),
    );
  }
}
