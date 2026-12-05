import '../../domain/entities/auth_session.dart';

/// DTO for `AuthenticatedUserResource` returned by IAM session endpoints.
class AuthenticatedUserDto {
  const AuthenticatedUserDto({
    required this.id,
    required this.username,
    required this.token,
    required this.refreshToken,
    required this.roles,
  });

  final int id;
  final String username;
  final String token;
  final String refreshToken;
  final List<String> roles;

  factory AuthenticatedUserDto.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = switch (rawId) {
      int v => v,
      num v => v.toInt(),
      String v => int.tryParse(v),
      _ => null,
    };
    final username = json['username'];
    final token = json['token'] ?? json['accessToken'];
    if (id == null || username is! String || token is! String) {
      throw const FormatException('Invalid AuthenticatedUserResource JSON');
    }

    final rawRoles = json['roles'];
    final parsedRoles = rawRoles is List
        ? rawRoles.whereType<String>().toList()
        : <String>[];

    return AuthenticatedUserDto(
      id: id,
      username: username,
      token: token,
      refreshToken: json['refreshToken'] as String? ?? '',
      roles: parsedRoles.isNotEmpty ? parsedRoles : const ['ROLE_USER'],
    );
  }

  AuthSession toDomain() => AuthSession(
        userId: id,
        username: username,
        accessToken: token,
        refreshToken: refreshToken,
        roles: roles,
      );
}

/// DTO for `UserResource` returned by `/api/v1/users/{userId}`.
class UserAccountDto {
  const UserAccountDto({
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

  factory UserAccountDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': int id,
        'username': String username,
        'roles': List<dynamic> roles,
        'accountStatus': String accountStatus,
        'emailVerified': bool emailVerified,
        'identityVerified': bool identityVerified,
      } =>
        UserAccountDto(
          id: id,
          username: username,
          roles: roles.whereType<String>().toList(),
          accountStatus: accountStatus,
          emailVerified: emailVerified,
          identityVerified: identityVerified,
        ),
      _ => throw const FormatException('Invalid UserResource JSON'),
    };
  }

  UserAccount toDomain() => UserAccount(
        id: id,
        username: username,
        roles: roles,
        accountStatus: accountStatus,
        emailVerified: emailVerified,
        identityVerified: identityVerified,
      );
}

/// DTO for `EmailVerificationSentResource`.
class EmailVerificationChallengeDto {
  const EmailVerificationChallengeDto({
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

  factory EmailVerificationChallengeDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'email': String email,
        'maskedEmail': String maskedEmail,
        'sessionActive': bool sessionActive,
        'expiresInSeconds': int expiresInSeconds,
        'message': String message,
      } =>
        EmailVerificationChallengeDto(
          email: email,
          maskedEmail: maskedEmail,
          sessionActive: sessionActive,
          expiresInSeconds: expiresInSeconds,
          message: message,
        ),
      _ => throw const FormatException(
          'Invalid EmailVerificationSentResource JSON',
        ),
    };
  }

  EmailVerificationChallenge toDomain() => EmailVerificationChallenge(
        email: email,
        maskedEmail: maskedEmail,
        sessionActive: sessionActive,
        expiresInSeconds: expiresInSeconds,
        message: message,
      );
}

/// DTO for `EmailVerificationResultResource`.
class EmailVerificationResultDto {
  const EmailVerificationResultDto({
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
  final String? verifiedAt;

  factory EmailVerificationResultDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'verified': bool verified,
        'email': String email,
        'status': String status,
        'verificationToken': String verificationToken,
      } =>
        EmailVerificationResultDto(
          verified: verified,
          email: email,
          status: status,
          verificationToken: verificationToken,
          onboardingToken: json['onboardingToken'] as String? ?? '',
          message: json['message'] as String? ?? 'Email verified.',
          verifiedAt: json['verifiedAt'] as String?,
        ),
      _ => throw const FormatException(
          'Invalid EmailVerificationResultResource JSON',
        ),
    };
  }

  EmailVerificationResult toDomain() => EmailVerificationResult(
        verified: verified,
        email: email,
        status: status,
        verificationToken: verificationToken,
        onboardingToken: onboardingToken,
        message: message,
        verifiedAt:
            verifiedAt != null ? DateTime.tryParse(verifiedAt!) : null,
      );
}

/// DTO for `PhoneVerificationConfirmationResource`.
class PhoneVerificationResultDto {
  const PhoneVerificationResultDto({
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
  final String? verifiedAt;

  factory PhoneVerificationResultDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'verified': bool verified,
        'phoneNumber': String phoneNumber,
        'status': String status,
        'verificationToken': String verificationToken,
        'message': String message,
      } =>
        PhoneVerificationResultDto(
          verified: verified,
          phoneNumber: phoneNumber,
          status: status,
          verificationToken: verificationToken,
          message: message,
          verifiedAt: json['verifiedAt'] as String?,
        ),
      _ => throw const FormatException(
          'Invalid PhoneVerificationConfirmationResource JSON',
        ),
    };
  }

  PhoneVerificationResult toDomain() => PhoneVerificationResult(
        verified: verified,
        phoneNumber: phoneNumber,
        status: status,
        verificationToken: verificationToken,
        message: message,
        verifiedAt:
            verifiedAt != null ? DateTime.tryParse(verifiedAt!) : null,
      );
}

/// Request DTO for atomic buyer registration (`POST /api/v1/auth/onboarding/complete`).
class CompleteBuyerOnboardingRequestDto {
  const CompleteBuyerOnboardingRequestDto(this.command);

  final BuyerOnboardingCommand command;

  Map<String, dynamic> toJson() {
    final dob = command.dateOfBirth;
    final formattedDob =
        '${dob.year.toString().padLeft(4, '0')}-'
        '${dob.month.toString().padLeft(2, '0')}-'
        '${dob.day.toString().padLeft(2, '0')}';

    return {
      'accountType': 'BUYER',
      'email': command.email.value,
      'password': command.password.value,
      'termsAccepted': command.termsAccepted,
      'verificationToken': command.verificationToken,
      'dni': command.dni.value,
      if (command.fullLegalNames != null && command.fullLegalNames!.isNotEmpty)
        'fullLegalNames': command.fullLegalNames,
      'dateOfBirth': formattedDob,
      'phoneCountryCode': command.phoneCountryCode,
      'mobilePhone': command.mobilePhone,
      'monthlyIncomeAmount': command.monthlyIncomeAmount,
      'monthlyIncomeCurrency': command.monthlyIncomeCurrency,
      'employmentStatus': command.employmentStatus,
    };
  }
}
