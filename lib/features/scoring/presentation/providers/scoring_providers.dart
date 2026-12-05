import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/providers/core_providers.dart';
import '../../application/use_cases/scoring_use_cases.dart';
import '../../domain/repositories/scoring_repository.dart';
import '../../infrastructure/datasources/scoring_remote_datasource.dart';
import '../../infrastructure/repositories/scoring_repository_impl.dart';
import '../controllers/scoring_controller.dart';

final scoringRemoteDataSourceProvider = Provider<ScoringRemoteDataSource>(
  (ref) => ScoringRemoteDataSource(apiClient: ref.watch(apiClientProvider)),
);

final scoringRepositoryProvider = Provider<ScoringRepository>(
  (ref) => ScoringRepositoryImpl(
    remoteDataSource: ref.watch(scoringRemoteDataSourceProvider),
  ),
);

final getPreloadedPreEvaluationUseCaseProvider =
    Provider<GetPreloadedPreEvaluationUseCase>(
  (ref) => GetPreloadedPreEvaluationUseCase(
    repository: ref.watch(scoringRepositoryProvider),
    eventBus: ref.watch(domainEventBusProvider),
  ),
);

final runCustomPreEvaluationUseCaseProvider =
    Provider<RunCustomPreEvaluationUseCase>(
  (ref) => RunCustomPreEvaluationUseCase(
    repository: ref.watch(scoringRepositoryProvider),
    eventBus: ref.watch(domainEventBusProvider),
  ),
);

final getCreditScoresUseCaseProvider = Provider<GetCreditScoresUseCase>(
  (ref) => GetCreditScoresUseCase(
    repository: ref.watch(scoringRepositoryProvider),
  ),
);

final deleteCreditScoreUseCaseProvider = Provider<DeleteCreditScoreUseCase>(
  (ref) => DeleteCreditScoreUseCase(
    repository: ref.watch(scoringRepositoryProvider),
  ),
);

final scoringControllerProvider =
    NotifierProvider<ScoringController, ScoringState>(
  ScoringController.new,
);
