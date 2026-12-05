import 'package:equatable/equatable.dart';

import '../value_objects/iam_value_objects.dart';

/// Authenticated JWT session returned upon sign-in, refresh, or onboarding.
class AuthSession extends Equatable {
  const AuthSession({
    required this.userId,
    required this.username,
    required this.accessToken,
    required this.refreshToken,
    required this.roles,
  });

  final int userId;
  final String username;
  final String accessToken;
  final String refreshToken;
  final List<String> roles;

  bool get isBuyer => roles.contains('ROLE_USER');

  @override
  List<Object?> get props => [
        userId,
        username,
        accessToken,
        refreshToken,
        roles,
      ];
}

/// User account summary from IAM.
class UserAccount extends Equatable {
  const UserAccount({
    required this.id,
    required this.username,
    required this.roles,
    required this.accountStatus,
    required this.emailVerified,
    required this.identityVerified,
  });

  final int id;
  final String username;
  final List<String> roles;
  final String accountStatus;
  final bool emailVerified;
  final bool identityVerified;

  bool get isActive => accountStatus == 'ACTIVE';

  @override
  List<Object?> get props => [
        id,
        username,
        roles,
        accountStatus,
        emailVerified,
        identityVerified,
      ];
}

/// Metadata returned when an email OTP challenge is dispatched.
class EmailVerificationChallenge extends Equatable {
  const EmailVerificationChallenge({
    required this.email,
    required this.maskedEmail,
    required this.sessionActive,
    required this.expiresInSeconds,
    required this.message,
  });

  final String email;
  final String maskedEmail;
  final bool sessionActive;
  final int expiresInSeconds;
  final String message;

  @override
  List<Object?> get props => [
        email,
        maskedEmail,
        sessionActive,
        expiresInSeconds,
        message,
      ];
}

/// Result returned when verifying a 6-digit email OTP code.
class EmailVerificationResult extends Equatable {
  const EmailVerificationResult({
    required this.verified,
    required this.email,
    required this.status,
    required this.verificationToken,
    required this.onboardingToken,
    required this.message,
    this.verifiedAt,
  });

  final bool verified;
  final String email;
  final String status;
  final String verificationToken;
  final String onboardingToken;
  final String message;
  final DateTime? verifiedAt;

  @override
  List<Object?> get props => [
        verified,
        email,
        status,
        verificationToken,
        onboardingToken,
        message,
        verifiedAt,
      ];
}

/// Result returned when confirming Firebase phone verification.
class PhoneVerificationResult extends Equatable {
  const PhoneVerificationResult({
    required this.verified,
    required this.phoneNumber,
    required this.status,
    required this.verificationToken,
    required this.message,
    this.verifiedAt,
  });

  final bool verified;
  final String phoneNumber;
  final String status;
  final String verificationToken;
  final String message;
  final DateTime? verifiedAt;

  @override
  List<Object?> get props => [
        verified,
        phoneNumber,
        status,
        verificationToken,
        message,
        verifiedAt,
      ];
}

/// Atomic buyer onboarding command (`accountType: BUYER`).
class BuyerOnboardingCommand extends Equatable {
  const BuyerOnboardingCommand({
    required this.email,
    required this.password,
    required this.termsAccepted,
    required this.verificationToken,
    required this.dni,
    required this.dateOfBirth,
    required this.phoneCountryCode,
    required this.mobilePhone,
    required this.monthlyIncomeAmount,
    required this.monthlyIncomeCurrency,
    required this.employmentStatus,
    this.fullLegalNames,
  });

  final EmailAddress email;
  final Password password;
  final bool termsAccepted;
  final String verificationToken;
  final DniNumber dni;
  final String? fullLegalNames;
  final DateTime dateOfBirth;
  final String phoneCountryCode;
  final String mobilePhone;
  final double monthlyIncomeAmount;
  final String monthlyIncomeCurrency;
  final String employmentStatus;

  @override
  List<Object?> get props => [
        email,
        password,
        termsAccepted,
        verificationToken,
        dni,
        fullLegalNames,
        dateOfBirth,
        phoneCountryCode,
        mobilePhone,
        monthlyIncomeAmount,
        monthlyIncomeCurrency,
        employmentStatus,
      ];
}
