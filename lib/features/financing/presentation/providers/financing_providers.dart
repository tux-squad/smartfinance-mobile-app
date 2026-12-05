import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/providers/core_providers.dart';
import '../../../analytics/application/use_cases/analytics_use_cases.dart';
import '../../../analytics/domain/repositories/analytics_repository.dart';
import '../../../analytics/infrastructure/datasources/analytics_remote_datasource.dart';
import '../../../analytics/infrastructure/repositories/analytics_repository_impl.dart';
import '../../../partners/application/use_cases/partners_use_cases.dart';
import '../../../partners/domain/repositories/partners_repository.dart';
import '../../../partners/infrastructure/datasources/partners_remote_datasource.dart';
import '../../../partners/infrastructure/repositories/partners_repository_impl.dart';
import '../../application/use_cases/credit_application_use_cases.dart';
import '../../application/use_cases/simulation_use_cases.dart';
import '../../domain/repositories/financing_repository.dart';
import '../../infrastructure/datasources/financing_remote_datasource.dart';
import '../../infrastructure/repositories/financing_repository_impl.dart';
import '../controllers/simulator_controller.dart';

final financingRemoteDataSourceProvider = Provider<FinancingRemoteDataSource>(
  (ref) => FinancingRemoteDataSource(apiClient: ref.watch(apiClientProvider)),
);

final financingRepositoryProvider = Provider<FinancingRepository>(
  (ref) => FinancingRepositoryImpl(
    remoteDataSource: ref.watch(financingRemoteDataSourceProvider),
  ),
);

final estimateInstallmentUseCaseProvider = Provider<EstimateInstallmentUseCase>(
  (ref) => EstimateInstallmentUseCase(
    repository: ref.watch(financingRepositoryProvider),
  ),
);

final createSimulationUseCaseProvider = Provider<CreateSimulationUseCase>(
  (ref) => CreateSimulationUseCase(
    repository: ref.watch(financingRepositoryProvider),
    eventBus: ref.watch(domainEventBusProvider),
  ),
);

final getSimulationsUseCaseProvider = Provider<GetSimulationsUseCase>(
  (ref) => GetSimulationsUseCase(
    repository: ref.watch(financingRepositoryProvider),
  ),
);

final getSimulationDetailsUseCaseProvider =
    Provider<GetSimulationDetailsUseCase>(
  (ref) => GetSimulationDetailsUseCase(
    repository: ref.watch(financingRepositoryProvider),
  ),
);

final getMultiBankOffersUseCaseProvider = Provider<GetMultiBankOffersUseCase>(
  (ref) => GetMultiBankOffersUseCase(
    repository: ref.watch(financingRepositoryProvider),
  ),
);

final applyFromSimulationUseCaseProvider = Provider<ApplyFromSimulationUseCase>(
  (ref) => ApplyFromSimulationUseCase(
    repository: ref.watch(financingRepositoryProvider),
    eventBus: ref.watch(domainEventBusProvider),
  ),
);

final deleteSimulationUseCaseProvider = Provider<DeleteSimulationUseCase>(
  (ref) => DeleteSimulationUseCase(
    repository: ref.watch(financingRepositoryProvider),
    eventBus: ref.watch(domainEventBusProvider),
  ),
);

final partnersRemoteDataSourceProvider = Provider<PartnersRemoteDataSource>(
  (ref) => PartnersRemoteDataSource(apiClient: ref.watch(apiClientProvider)),
);

final partnersRepositoryProvider = Provider<PartnersRepository>(
  (ref) => PartnersRepositoryImpl(
    remoteDataSource: ref.watch(partnersRemoteDataSourceProvider),
  ),
);

final getFinancialEntitiesUseCaseProvider =
    Provider<GetFinancialEntitiesUseCase>(
  (ref) => GetFinancialEntitiesUseCase(
    repository: ref.watch(partnersRepositoryProvider),
  ),
);

final analyticsRemoteDataSourceProvider = Provider<AnalyticsRemoteDataSource>(
  (ref) => AnalyticsRemoteDataSource(apiClient: ref.watch(apiClientProvider)),
);

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => AnalyticsRepositoryImpl(
    remoteDataSource: ref.watch(analyticsRemoteDataSourceProvider),
  ),
);

final getExchangeRateUseCaseProvider = Provider<GetExchangeRateUseCase>(
  (ref) => GetExchangeRateUseCase(
    repository: ref.watch(analyticsRepositoryProvider),
  ),
);

final simulatorControllerProvider =
    NotifierProvider<SimulatorController, SimulatorState>(
  SimulatorController.new,
);
