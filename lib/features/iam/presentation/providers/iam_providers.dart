import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/providers/core_providers.dart';
import '../../../profiles/application/use_cases/lookup_reniec_dni_use_case.dart';
import '../../../profiles/domain/repositories/profiles_repository.dart';
import '../../../profiles/infrastructure/datasources/profiles_remote_datasource.dart';
import '../../../profiles/infrastructure/repositories/profiles_repository_impl.dart';
import '../../application/use_cases/account_recovery_use_cases.dart';
import '../../application/use_cases/onboarding_use_cases.dart';
import '../../application/use_cases/sign_in_use_case.dart';
import '../../domain/repositories/iam_repository.dart';
import '../../infrastructure/datasources/iam_remote_datasource.dart';
import '../../infrastructure/repositories/iam_repository_impl.dart';
import '../controllers/auth_controller.dart';

final iamRemoteDataSourceProvider = Provider<IamRemoteDataSource>(
  (ref) => IamRemoteDataSource(apiClient: ref.watch(apiClientProvider)),
);

final iamRepositoryProvider = Provider<IamRepository>(
  (ref) => IamRepositoryImpl(
    remoteDataSource: ref.watch(iamRemoteDataSourceProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  ),
);

final signInUseCaseProvider = Provider<SignInUseCase>(
  (ref) => SignInUseCase(
    repository: ref.watch(iamRepositoryProvider),
    eventBus: ref.watch(domainEventBusProvider),
  ),
);

final signOutUseCaseProvider = Provider<SignOutUseCase>(
  (ref) => SignOutUseCase(
    repository: ref.watch(iamRepositoryProvider),
    eventBus: ref.watch(domainEventBusProvider),
  ),
);

final sendEmailVerificationUseCaseProvider =
    Provider<SendEmailVerificationUseCase>(
  (ref) => SendEmailVerificationUseCase(
    repository: ref.watch(iamRepositoryProvider),
  ),
);

final verifyEmailOtpUseCaseProvider = Provider<VerifyEmailOtpUseCase>(
  (ref) => VerifyEmailOtpUseCase(
    repository: ref.watch(iamRepositoryProvider),
  ),
);

final completeBuyerOnboardingUseCaseProvider =
    Provider<CompleteBuyerOnboardingUseCase>(
  (ref) => CompleteBuyerOnboardingUseCase(
    repository: ref.watch(iamRepositoryProvider),
    eventBus: ref.watch(domainEventBusProvider),
  ),
);

final requestPasswordRecoveryUseCaseProvider =
    Provider<RequestPasswordRecoveryUseCase>(
  (ref) => RequestPasswordRecoveryUseCase(
    repository: ref.watch(iamRepositoryProvider),
  ),
);

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>(
  (ref) => ResetPasswordUseCase(
    repository: ref.watch(iamRepositoryProvider),
  ),
);

final profilesRemoteDataSourceProvider = Provider<ProfilesRemoteDataSource>(
  (ref) => ProfilesRemoteDataSource(apiClient: ref.watch(apiClientProvider)),
);

final profilesRepositoryProvider = Provider<ProfilesRepository>(
  (ref) => ProfilesRepositoryImpl(
    remoteDataSource: ref.watch(profilesRemoteDataSourceProvider),
  ),
);

final lookupReniecDniUseCaseProvider = Provider<LookupReniecDniUseCase>(
  (ref) => LookupReniecDniUseCase(
    repository: ref.watch(profilesRepositoryProvider),
  ),
);

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
