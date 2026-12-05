import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/providers/core_providers.dart';
import '../../../projections/application/use_cases/projections_use_cases.dart';
import '../../../projections/domain/repositories/projections_repository.dart';
import '../../../projections/infrastructure/datasources/projections_remote_datasource.dart';
import '../../../projections/infrastructure/repositories/projections_repository_impl.dart';
import '../../application/use_cases/catalog_use_cases.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../infrastructure/datasources/catalog_remote_datasource.dart';
import '../../infrastructure/repositories/catalog_repository_impl.dart';
import '../controllers/catalog_controller.dart';

final catalogRemoteDataSourceProvider = Provider<CatalogRemoteDataSource>(
  (ref) => CatalogRemoteDataSource(apiClient: ref.watch(apiClientProvider)),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepositoryImpl(
    remoteDataSource: ref.watch(catalogRemoteDataSourceProvider),
  ),
);

final getVehicleBrandsUseCaseProvider = Provider<GetVehicleBrandsUseCase>(
  (ref) => GetVehicleBrandsUseCase(
    repository: ref.watch(catalogRepositoryProvider),
  ),
);

final searchVehiclesUseCaseProvider = Provider<SearchVehiclesUseCase>(
  (ref) => SearchVehiclesUseCase(
    repository: ref.watch(catalogRepositoryProvider),
  ),
);

final getVehicleDetailsUseCaseProvider = Provider<GetVehicleDetailsUseCase>(
  (ref) => GetVehicleDetailsUseCase(
    repository: ref.watch(catalogRepositoryProvider),
    eventBus: ref.watch(domainEventBusProvider),
  ),
);

final compareVehiclesUseCaseProvider = Provider<CompareVehiclesUseCase>(
  (ref) => CompareVehiclesUseCase(
    eventBus: ref.watch(domainEventBusProvider),
  ),
);

final projectionsRemoteDataSourceProvider =
    Provider<ProjectionsRemoteDataSource>(
  (ref) => ProjectionsRemoteDataSource(
    apiClient: ref.watch(apiClientProvider),
  ),
);

final projectionsRepositoryProvider = Provider<ProjectionsRepository>(
  (ref) => ProjectionsRepositoryImpl(
    remoteDataSource: ref.watch(projectionsRemoteDataSourceProvider),
  ),
);

final getPublicVehicleDepreciationUseCaseProvider =
    Provider<GetPublicVehicleDepreciationUseCase>(
  (ref) => GetPublicVehicleDepreciationUseCase(
    repository: ref.watch(projectionsRepositoryProvider),
  ),
);

final catalogControllerProvider =
    NotifierProvider<CatalogController, CatalogState>(
  CatalogController.new,
);
