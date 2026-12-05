import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/result/result.dart';
import '../../../iam/presentation/providers/iam_providers.dart';
import '../../domain/entities/customer_profile.dart';
import '../providers/profile_providers.dart';

/// Immutable UI state for the Buyer Profile screen.
class ProfileState extends Equatable {
  const ProfileState({
    this.isLoading = false,
    this.isSaving = false,
    this.profile,
    this.errorMessage,
    this.infoMessage,
  });

  final bool isLoading;
  final bool isSaving;
  final CustomerProfile? profile;
  final String? errorMessage;
  final String? infoMessage;

  ProfileState copyWith({
    bool? isLoading,
    bool? isSaving,
    CustomerProfile? profile,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      profile: profile ?? this.profile,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSaving,
        profile,
        errorMessage,
        infoMessage,
      ];
}

/// Controller loading and updating the authenticated buyer's RENIEC profile.
class ProfileController extends Notifier<ProfileState> {
  @override
  ProfileState build() => const ProfileState();

  Future<void> loadProfile() async {
    final session = ref.read(authControllerProvider).session;
    if (session == null) return;

    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);

    final result = await ref
        .read(getProfileByUserIdUseCaseProvider)
        .call(session.userId.toString());

    switch (result) {
      case Success<CustomerProfile>(:final value):
        state = state.copyWith(isLoading: false, profile: value);
      case Err<CustomerProfile>(:final failure):
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
    }
  }

  Future<bool> updateProfile({
    required String phoneCountryCode,
    required String mobilePhone,
    required double monthlyIncomeAmount,
    required String monthlyIncomeCurrency,
    required String employmentStatus,
  }) async {
    final current = state.profile;
    if (current == null) return false;

    state = state.copyWith(isSaving: true, clearError: true, clearInfo: true);

    final result = await ref.read(updateProfileUseCaseProvider).call(
          profileId: current.id,
          email: current.email,
          nationalId: current.nationalId,
          fullLegalNames: current.fullLegalNames,
          dateOfBirth: current.dateOfBirth,
          phoneCountryCode: phoneCountryCode,
          mobilePhone: mobilePhone,
          monthlyIncomeAmount: monthlyIncomeAmount,
          monthlyIncomeCurrency: monthlyIncomeCurrency,
          employmentStatus: employmentStatus,
        );

    switch (result) {
      case Success<CustomerProfile>(:final value):
        state = state.copyWith(
          isSaving: false,
          profile: value,
          infoMessage: 'Profile updated successfully.',
        );
        return true;
      case Err<CustomerProfile>(:final failure):
        state = state.copyWith(
          isSaving: false,
          errorMessage: failure.message,
        );
        return false;
    }
  }
}
