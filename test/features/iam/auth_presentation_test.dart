import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartfinance_mobile_app/core/domain/result/result.dart';
import 'package:smartfinance_mobile_app/features/iam/domain/entities/auth_session.dart';
import 'package:smartfinance_mobile_app/features/iam/domain/repositories/iam_repository.dart';
import 'package:smartfinance_mobile_app/features/iam/domain/value_objects/iam_value_objects.dart';
import 'package:smartfinance_mobile_app/features/iam/presentation/providers/iam_providers.dart';
import 'package:smartfinance_mobile_app/features/profiles/domain/entities/customer_profile.dart';
import 'package:smartfinance_mobile_app/features/profiles/domain/repositories/profiles_repository.dart';
import 'package:smartfinance_mobile_app/main.dart';

class _FakeIamRepository implements IamRepository {
  @override
  Future<Result<AuthSession>> completeBuyerOnboarding(
    BuyerOnboardingCommand command,
  ) async {
    return const Success(
      AuthSession(
        userId: 202,
        username: 'newbuyer@example.com',
        accessToken: 'jwt-new',
        refreshToken: 'refresh-new',
        roles: ['ROLE_USER'],
      ),
    );
  }

  @override
  Future<Result<UserAccount>> getUserAccount(int userId) {
    throw UnimplementedError();
  }

  @override
  Future<Result<AuthSession>> refreshSession(String refreshToken) {
    throw UnimplementedError();
  }

  @override
  Future<Result<String>> requestPasswordRecovery(EmailAddress username) async {
    return const Success('Recovery email sent.');
  }

  @override
  Future<Result<String>> resetPassword({
    required String resetToken,
    required Password newPassword,
  }) async {
    return const Success('Password reset.');
  }

  @override
  Future<Result<EmailVerificationChallenge>> sendEmailVerification(
    EmailAddress email,
  ) async {
    return Success(
      EmailVerificationChallenge(
        email: email.value,
        maskedEmail: 'n***@example.com',
        sessionActive: true,
        expiresInSeconds: 300,
        message: 'OTP sent to your email.',
      ),
    );
  }

  @override
  Future<Result<AuthSession>> signIn({
    required EmailAddress username,
    required Password password,
  }) async {
    return Success(
      AuthSession(
        userId: 101,
        username: username.value,
        accessToken: 'jwt-101',
        refreshToken: 'refresh-101',
        roles: const ['ROLE_USER'],
      ),
    );
  }

  @override
  Future<Result<AuthSession>> signInWithGoogle(String idToken) {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> signOut() async => const Success(null);

  @override
  Future<Result<EmailVerificationResult>> verifyEmailOtp({
    required EmailAddress email,
    required OtpCode code,
  }) async {
    return Success(
      EmailVerificationResult(
        verified: true,
        email: email.value,
        status: 'VERIFIED',
        verificationToken: 'verif-token-1',
        onboardingToken: 'onboard-token-1',
        message: 'Email verified.',
      ),
    );
  }

  @override
  Future<Result<PhoneVerificationResult>> verifyFirebasePhone(
    String firebaseIdToken,
  ) {
    throw UnimplementedError();
  }
}

class _FakeProfilesRepository implements ProfilesRepository {
  @override
  Future<Result<CustomerProfile>> createProfile(SaveProfileCommand command) {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> deleteProfile(String profileId) {
    throw UnimplementedError();
  }

  @override
  Future<Result<CustomerProfile>> getProfileById(String profileId) {
    throw UnimplementedError();
  }

  @override
  Future<Result<CustomerProfile>> getProfileByUserId(String userId) {
    throw UnimplementedError();
  }

  @override
  Future<Result<ReniecDniInfo>> lookupReniecDni(
    DniNumber dni, {
    String? onboardingToken,
  }) async {
    return Success(
      ReniecDniInfo(
        dni: dni.value,
        verificationDigit: '9',
        firstNames: 'JUAN CARLOS',
        paternalSurname: 'PEREZ',
        maternalSurname: 'LOPEZ',
        fullLegalName: 'JUAN CARLOS PEREZ LOPEZ',
        department: 'LIMA',
        province: 'LIMA',
        district: 'MIRAFLORES',
        address: 'AV LARCO 100',
        fullAddress: 'AV LARCO 100, MIRAFLORES',
        ubigeoReniec: '140115',
        ubigeoSunat: '150122',
        ubigeo: const ['15', '01', '22'],
      ),
    );
  }

  @override
  Future<Result<CustomerProfile>> updateProfile({
    required String profileId,
    required SaveProfileCommand command,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  group('Auth Presentation Widget Tests', () {
    testWidgets('SignInPage shows validation error and signs in to Catalog', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            iamRepositoryProvider.overrideWithValue(_FakeIamRepository()),
            profilesRepositoryProvider
                .overrideWithValue(_FakeProfilesRepository()),
          ],
          child: const SmartFinanceApp(),
        ),
      );
      await tester.pumpAndSettle();

      final submitButton = find.byKey(const ValueKey('signin_submit_button'));
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      expect(find.text('Please enter a valid email address.'), findsOneWidget);

      // Fill valid credentials and sign in
      await tester.enterText(
        find.byKey(const ValueKey('signin_email_field')),
        'buyer@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('signin_password_field')),
        'Password123!',
      );
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(find.text('Vehicle Catalog'), findsNWidgets(2));
    });

    testWidgets(
        'RegisterOnboardingPage completes 3-step flow with RENIEC auto-fill', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            iamRepositoryProvider.overrideWithValue(_FakeIamRepository()),
            profilesRepositoryProvider
                .overrideWithValue(_FakeProfilesRepository()),
          ],
          child: const SmartFinanceApp(),
        ),
      );
      await tester.pumpAndSettle();

      final gotoRegister = find.byKey(const ValueKey('goto_register_button'));
      await tester.ensureVisible(gotoRegister);
      await tester.tap(gotoRegister);
      await tester.pumpAndSettle();

      // Step 1: Email
      await tester.enterText(
        find.byKey(const ValueKey('onboarding_email_field')),
        'newbuyer@example.com',
      );
      await tester.tap(find.byKey(const ValueKey('send_otp_button')));
      await tester.pumpAndSettle();

      // Step 2: OTP
      expect(
        find.byKey(const ValueKey('onboarding_otp_field')),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('onboarding_otp_field')),
        '123456',
      );
      await tester.tap(find.byKey(const ValueKey('verify_otp_button')));
      await tester.pumpAndSettle();

      // Step 3: DNI + RENIEC auto-fill + complete
      await tester.enterText(
        find.byKey(const ValueKey('onboarding_dni_field')),
        '70123456',
      );
      await tester.tap(find.byKey(const ValueKey('reniec_lookup_button')));
      await tester.pumpAndSettle();

      expect(find.text('JUAN CARLOS PEREZ LOPEZ'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('onboarding_phone_field')),
        '987654321',
      );
      await tester.enterText(
        find.byKey(const ValueKey('onboarding_income_field')),
        '5500',
      );
      await tester.enterText(
        find.byKey(const ValueKey('onboarding_password_field')),
        'StrongPass123',
      );

      final completeButton =
          find.byKey(const ValueKey('complete_onboarding_button'));
      await tester.ensureVisible(completeButton);
      await tester.tap(completeButton);
      await tester.pumpAndSettle();

      expect(find.text('Vehicle Catalog'), findsNWidgets(2));
    });

    testWidgets('Language toggle pill switches SignInPage between EN and ES', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            iamRepositoryProvider.overrideWithValue(_FakeIamRepository()),
            profilesRepositoryProvider
                .overrideWithValue(_FakeProfilesRepository()),
          ],
          child: const SmartFinanceApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lang_toggle_es')));
      await tester.pumpAndSettle();
      expect(find.text('Bienvenido de nuevo'), findsOneWidget);
    });
  });
}
