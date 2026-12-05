import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/providers/core_providers.dart';
import '../../../iam/presentation/providers/iam_providers.dart';
import '../../application/use_cases/profile_use_cases.dart';
import '../controllers/profile_controller.dart';

final getProfileByUserIdUseCaseProvider = Provider<GetProfileByUserIdUseCase>(
  (ref) => GetProfileByUserIdUseCase(
    repository: ref.watch(profilesRepositoryProvider),
  ),
);

final updateProfileUseCaseProvider = Provider<UpdateProfileUseCase>(
  (ref) => UpdateProfileUseCase(
    repository: ref.watch(profilesRepositoryProvider),
    eventBus: ref.watch(domainEventBusProvider),
  ),
);

final profileControllerProvider =
    NotifierProvider<ProfileController, ProfileState>(
  ProfileController.new,
);
