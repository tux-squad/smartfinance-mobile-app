import '../../../../core/domain/events/domain_event.dart';
import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/events/iam_domain_events.dart';
import '../../domain/repositories/iam_repository.dart';
import '../../domain/value_objects/iam_value_objects.dart';

/// Dispatches a 6-digit email verification OTP without creating a user row.
class SendEmailVerificationUseCase {
  const SendEmailVerificationUseCase({required IamRepository repository})
      : _repository = repository;

  final IamRepository _repository;

  Future<Result<EmailVerificationChallenge>> call(String email) {
    return switch (EmailAddress.create(email)) {
      Err<EmailAddress>(:final failure) => Future.value(Err(failure)),
      Success<EmailAddress>(:final value) =>
        _repository.sendEmailVerification(value),
    };
  }
}

/// Verifies the 6-digit email OTP and obtains verification + onboarding tokens.
class VerifyEmailOtpUseCase {
  const VerifyEmailOtpUseCase({required IamRepository repository})
      : _repository = repository;

  final IamRepository _repository;

  Future<Result<EmailVerificationResult>> call({
    required String email,
    required String code,
  }) {
    final emailResult = EmailAddress.create(email);
    if (emailResult case Err<EmailAddress>(:final failure)) {
      return Future.value(Err(failure));
    }
    final otpResult = OtpCode.create(code);
    if (otpResult case Err<OtpCode>(:final failure)) {
      return Future.value(Err(failure));
    }

    return _repository.verifyEmailOtp(
      email: (emailResult as Success<EmailAddress>).value,
      code: (otpResult as Success<OtpCode>).value,
    );
  }
}

/// Executes atomic buyer onboarding and publishes domain events upon success.
class CompleteBuyerOnboardingUseCase {
  const CompleteBuyerOnboardingUseCase({
    required IamRepository repository,
    required DomainEventBus eventBus,
  })  : _repository = repository,
        _eventBus = eventBus;

  final IamRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<AuthSession>> call({
    required String email,
    required String password,
    required bool termsAccepted,
    required String verificationToken,
    required String dni,
    String? fullLegalNames,
    required DateTime dateOfBirth,
    required String phoneCountryCode,
    required String mobilePhone,
    required double monthlyIncomeAmount,
    required String monthlyIncomeCurrency,
    required String employmentStatus,
  }) async {
    if (!termsAccepted) {
      return const Err(
        ValidationFailure(message: 'Terms and conditions must be accepted.'),
      );
    }
    if (verificationToken.trim().isEmpty) {
      return const Err(
        ValidationFailure(message: 'Email verification token is required.'),
      );
    }
    if (monthlyIncomeAmount < 0) {
      return const Err(
        ValidationFailure(message: 'Monthly income cannot be negative.'),
      );
    }
    if (monthlyIncomeCurrency.trim().length != 3) {
      return const Err(
        ValidationFailure(message: 'Currency must be a 3-letter ISO code.'),
      );
    }

    final emailResult = EmailAddress.create(email);
    if (emailResult case Err<EmailAddress>(:final failure)) {
      return Err(failure);
    }
    final passwordResult = Password.create(password);
    if (passwordResult case Err<Password>(:final failure)) {
      return Err(failure);
    }
    final dniResult = DniNumber.create(dni);
    if (dniResult case Err<DniNumber>(:final failure)) {
      return Err(failure);
    }

    final command = BuyerOnboardingCommand(
      email: (emailResult as Success<EmailAddress>).value,
      password: (passwordResult as Success<Password>).value,
      termsAccepted: termsAccepted,
      verificationToken: verificationToken.trim(),
      dni: (dniResult as Success<DniNumber>).value,
      fullLegalNames: fullLegalNames?.trim(),
      dateOfBirth: dateOfBirth,
      phoneCountryCode: phoneCountryCode.trim(),
      mobilePhone: mobilePhone.trim(),
      monthlyIncomeAmount: monthlyIncomeAmount,
      monthlyIncomeCurrency: monthlyIncomeCurrency.trim().toUpperCase(),
      employmentStatus: employmentStatus.trim(),
    );

    final result = await _repository.completeBuyerOnboarding(command);
    if (result case Success<AuthSession>(value: final session)) {
      _eventBus.publish(
        BuyerOnboardedEvent(
          userId: session.userId,
          username: session.username,
        ),
      );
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

/// Verifies a Firebase phone ID token with the IAM backend.
class VerifyFirebasePhoneUseCase {
  const VerifyFirebasePhoneUseCase({required IamRepository repository})
      : _repository = repository;

  final IamRepository _repository;

  Future<Result<PhoneVerificationResult>> call(String firebaseIdToken) {
    final trimmed = firebaseIdToken.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Firebase ID token is required.'),
        ),
      );
    }
    return _repository.verifyFirebasePhone(trimmed);
  }
}
