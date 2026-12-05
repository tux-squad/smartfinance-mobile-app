import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/result/result.dart';
import '../../../financing/presentation/providers/financing_providers.dart';
import '../../../profiles/domain/entities/customer_profile.dart';
import '../../../profiles/presentation/providers/profile_providers.dart';
import '../../../scoring/presentation/providers/scoring_providers.dart';
import '../../domain/entities/auth_session.dart';
import '../providers/iam_providers.dart';

enum AuthStatus {
  unauthenticated,
  authenticating,
  authenticated,
}

/// Immutable state for buyer authentication and 3-step atomic onboarding.
class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.session,
    this.errorMessage,
    this.infoMessage,
    this.onboardingStep = 0,
    this.pendingEmail,
    this.verificationToken,
    this.onboardingToken,
    this.reniecInfo,
    this.isBusy = false,
    this.isLookingUpDni = false,
    this.isSuccessMorph = false,
  });

  final AuthStatus status;
  final AuthSession? session;
  final String? errorMessage;
  final String? infoMessage;
  final int onboardingStep;
  final String? pendingEmail;
  final String? verificationToken;
  final String? onboardingToken;
  final ReniecDniInfo? reniecInfo;
  final bool isBusy;
  final bool isLookingUpDni;
  final bool isSuccessMorph;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
    int? onboardingStep,
    String? pendingEmail,
    String? verificationToken,
    String? onboardingToken,
    ReniecDniInfo? reniecInfo,
    bool? isBusy,
    bool? isLookingUpDni,
    bool? isSuccessMorph,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: session ?? this.session,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
      onboardingStep: onboardingStep ?? this.onboardingStep,
      pendingEmail: pendingEmail ?? this.pendingEmail,
      verificationToken: verificationToken ?? this.verificationToken,
      onboardingToken: onboardingToken ?? this.onboardingToken,
      reniecInfo: reniecInfo ?? this.reniecInfo,
      isBusy: isBusy ?? this.isBusy,
      isLookingUpDni: isLookingUpDni ?? this.isLookingUpDni,
      isSuccessMorph: isSuccessMorph ?? this.isSuccessMorph,
    );
  }

  @override
  List<Object?> get props => [
        status,
        session,
        errorMessage,
        infoMessage,
        onboardingStep,
        pendingEmail,
        verificationToken,
        onboardingToken,
        reniecInfo,
        isBusy,
        isLookingUpDni,
        isSuccessMorph,
      ];
}

/// Riverpod controller orchestrating buyer login, onboarding, and recovery.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  void clearFeedback() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }

  void setOnboardingStep(int step) {
    state = state.copyWith(onboardingStep: step, clearError: true);
  }

  void resetOnboarding() {
    state = const AuthState();
  }

  void _resetUserScopedState() {
    ref.invalidate(profileControllerProvider);
    ref.invalidate(scoringControllerProvider);
    ref.invalidate(applicationsControllerProvider);
    ref.invalidate(simulatorControllerProvider);
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(
      status: AuthStatus.authenticating,
      isBusy: true,
      clearError: true,
      clearInfo: true,
      isSuccessMorph: false,
    );

    final result = await ref.read(signInUseCaseProvider)(
          email: email,
          password: password,
        );

    switch (result) {
      case Success<AuthSession>(:final value):
        _resetUserScopedState();
        state = state.copyWith(
          status: AuthStatus.authenticated,
          session: value,
          isBusy: false,
          isSuccessMorph: true,
        );
        return true;
      case Err<AuthSession>(:final failure):
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          isBusy: false,
          isSuccessMorph: false,
          errorMessage: failure.message,
        );
        return false;
    }
  }

  Future<bool> sendEmailVerification(String email) async {
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    final result = await ref.read(sendEmailVerificationUseCaseProvider)(email);

    switch (result) {
      case Success<EmailVerificationChallenge>(:final value):
        state = state.copyWith(
          isBusy: false,
          pendingEmail: value.email,
          onboardingStep: 1,
          infoMessage: value.message,
        );
        return true;
      case Err<EmailVerificationChallenge>(:final failure):
        state = state.copyWith(
          isBusy: false,
          errorMessage: failure.message,
        );
        return false;
    }
  }

  Future<bool> verifyEmailOtp(String code) async {
    final email = state.pendingEmail ?? '';
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);

    final result = await ref.read(verifyEmailOtpUseCaseProvider)(
          email: email,
          code: code,
        );

    switch (result) {
      case Success<EmailVerificationResult>(:final value):
        state = state.copyWith(
          isBusy: false,
          verificationToken: value.verificationToken,
          onboardingToken: value.onboardingToken,
          onboardingStep: 2,
          infoMessage: value.message,
        );
        return true;
      case Err<EmailVerificationResult>(:final failure):
        state = state.copyWith(
          isBusy: false,
          errorMessage: failure.message,
        );
        return false;
    }
  }

  Future<ReniecDniInfo?> lookupReniecDni(String dni) async {
    state = state.copyWith(isLookingUpDni: true, clearError: true);
    final result = await ref.read(lookupReniecDniUseCaseProvider)(
          dni,
          onboardingToken: state.onboardingToken,
        );

    switch (result) {
      case Success<ReniecDniInfo>(:final value):
        state = state.copyWith(isLookingUpDni: false, reniecInfo: value);
        return value;
      case Err<ReniecDniInfo>(:final failure):
        state = state.copyWith(
          isLookingUpDni: false,
          errorMessage: failure.message,
        );
        return null;
    }
  }

  Future<bool> completeBuyerOnboarding({
    required String password,
    required bool termsAccepted,
    required String dni,
    String? fullLegalNames,
    required DateTime dateOfBirth,
    required String phoneCountryCode,
    required String mobilePhone,
    required double monthlyIncomeAmount,
    required String monthlyIncomeCurrency,
    required String employmentStatus,
  }) async {
    state = state.copyWith(
      status: AuthStatus.authenticating,
      isBusy: true,
      clearError: true,
      clearInfo: true,
    );

    final result = await ref.read(completeBuyerOnboardingUseCaseProvider)(
          email: state.pendingEmail ?? '',
          password: password,
          termsAccepted: termsAccepted,
          verificationToken: state.verificationToken ?? '',
          dni: dni,
          fullLegalNames: fullLegalNames,
          dateOfBirth: dateOfBirth,
          phoneCountryCode: phoneCountryCode,
          mobilePhone: mobilePhone,
          monthlyIncomeAmount: monthlyIncomeAmount,
          monthlyIncomeCurrency: monthlyIncomeCurrency,
          employmentStatus: employmentStatus,
        );

    switch (result) {
      case Success<AuthSession>(:final value):
        _resetUserScopedState();
        state = state.copyWith(
          status: AuthStatus.authenticated,
          session: value,
          isBusy: false,
          isSuccessMorph: true,
        );
        return true;
      case Err<AuthSession>(:final failure):
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          isBusy: false,
          errorMessage: failure.message,
        );
        return false;
    }
  }

  Future<bool> requestPasswordRecovery(String email) async {
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    final result = await ref.read(requestPasswordRecoveryUseCaseProvider)(email);
    switch (result) {
      case Success<String>(:final value):
        state = state.copyWith(isBusy: false, infoMessage: value);
        return true;
      case Err<String>(:final failure):
        state = state.copyWith(isBusy: false, errorMessage: failure.message);
        return false;
    }
  }

  Future<bool> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    final result = await ref.read(resetPasswordUseCaseProvider)(
          resetToken: resetToken,
          newPassword: newPassword,
        );
    switch (result) {
      case Success<String>(:final value):
        state = state.copyWith(isBusy: false, infoMessage: value);
        return true;
      case Err<String>(:final failure):
        state = state.copyWith(isBusy: false, errorMessage: failure.message);
        return false;
    }
  }

  Future<void> signOut() async {
    await ref.read(signOutUseCaseProvider)();
    _resetUserScopedState();
    state = const AuthState();
  }
}
