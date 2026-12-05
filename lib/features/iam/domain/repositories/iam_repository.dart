import '../../../../core/domain/result/result.dart';
import '../entities/auth_session.dart';
import '../value_objects/iam_value_objects.dart';

/// Repository contract for buyer authentication, onboarding, and user lookup.
abstract interface class IamRepository {
  Future<Result<EmailVerificationChallenge>> sendEmailVerification(
    EmailAddress email,
  );

  Future<Result<EmailVerificationResult>> verifyEmailOtp({
    required EmailAddress email,
    required OtpCode code,
  });

  Future<Result<AuthSession>> completeBuyerOnboarding(
    BuyerOnboardingCommand command,
  );

  Future<Result<AuthSession>> signIn({
    required EmailAddress username,
    required Password password,
  });

  Future<Result<AuthSession>> refreshSession(String refreshToken);

  Future<Result<void>> signOut();

  Future<Result<String>> requestPasswordRecovery(EmailAddress username);

  Future<Result<String>> resetPassword({
    required String resetToken,
    required Password newPassword,
  });

  Future<Result<AuthSession>> signInWithGoogle(String idToken);

  Future<Result<PhoneVerificationResult>> verifyFirebasePhone(
    String firebaseIdToken,
  );

  Future<Result<UserAccount>> getUserAccount(int userId);
}
