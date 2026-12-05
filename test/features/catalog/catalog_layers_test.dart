import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:smartfinance_mobile_app/core/config/app_config.dart';
import 'package:smartfinance_mobile_app/core/domain/events/domain_event.dart';
import 'package:smartfinance_mobile_app/core/domain/failures/failure.dart';
import 'package:smartfinance_mobile_app/core/domain/result/result.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/network/api_client.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/network/paginated_response.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/storage/token_storage.dart';
import 'package:smartfinance_mobile_app/features/catalog/application/use_cases/catalog_use_cases.dart';
import 'package:smartfinance_mobile_app/features/catalog/domain/entities/vehicle.dart';
import 'package:smartfinance_mobile_app/features/catalog/domain/events/catalog_domain_events.dart';
import 'package:smartfinance_mobile_app/features/catalog/domain/value_objects/catalog_value_objects.dart';
import 'package:smartfinance_mobile_app/features/catalog/infrastructure/datasources/catalog_remote_datasource.dart';
import 'package:smartfinance_mobile_app/features/catalog/infrastructure/repositories/catalog_repository_impl.dart';

class _EmptyTokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}

  @override
  Future<String?> readAccessToken() async => null;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}
}

Vehicle _sampleVehicle({
  required String id,
  required double priceAmount,
  required int year,
}) {
  return Vehicle(
    id: id,
    userId: 'dealer-1',
    financialEntityId: 'bank-1',
    brand: 'Toyota',
    model: 'Corolla',
    manufactureYear: year,
    condition: VehicleCondition.newVehicle,
    priceAmount: priceAmount,
    currency: 'USD',
    status: VehicleStatus.active,
    images: const [],
    inspectionVerified: true,
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  group('Catalog Value Objects & Comparison', () {
    test('VehicleFilter rejects invalid price range and page size > 50', () {
      expect(
        VehicleFilter.create(minPrice: 30000, maxPrice: 20000),
        isA<Err<VehicleFilter>>(),
      );
      expect(
        VehicleFilter.create(size: 51),
        isA<Err<VehicleFilter>>(),
      );
      expect(
        VehicleFilter.create(brand: 'Toyota', size: 10),
        isA<Success<VehicleFilter>>(),
      );
    });

    test('CompareVehiclesUseCase highlights lowest price and newest year',
        () async {
      final bus = InMemoryDomainEventBus();
      final events = <VehiclesComparedEvent>[];
      final sub = bus.on<VehiclesComparedEvent>().listen(events.add);

      final useCase = CompareVehiclesUseCase(eventBus: bus);
      final result = useCase([
        _sampleVehicle(id: 'v-1', priceAmount: 26000, year: 2024),
        _sampleVehicle(id: 'v-2', priceAmount: 22500, year: 2025),
      ]);
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<VehicleComparison>>());
      final comparison = (result as Success<VehicleComparison>).value;
      expect(comparison.lowestPriceVehicleId, 'v-2');
      expect(comparison.newestYearVehicleId, 'v-2');
      expect(events, hasLength(1));

      await sub.cancel();
      await bus.dispose();
    });

    test('CompareVehiclesUseCase rejects duplicates or < 2 vehicles', () async {
      final bus = InMemoryDomainEventBus();
      final useCase = CompareVehiclesUseCase(eventBus: bus);

      expect(
        useCase([_sampleVehicle(id: 'v-1', priceAmount: 20000, year: 2024)]),
        isA<Err<VehicleComparison>>(),
      );
      expect(
        useCase([
          _sampleVehicle(id: 'v-1', priceAmount: 20000, year: 2024),
          _sampleVehicle(id: 'v-1', priceAmount: 20000, year: 2024),
        ]),
        isA<Err<VehicleComparison>>(),
      );

      await bus.dispose();
    });
  });

  group('Catalog Application & Infrastructure Layers', () {
    test('SearchVehiclesUseCase passes query filters and parses Page<Vehicle>',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/vehicles');
        expect(request.url.queryParameters['brand'], 'Toyota');
        expect(request.url.queryParameters['condition'], 'NEW');
        expect(request.headers.containsKey('Authorization'), isFalse);

        return http.Response(
          jsonEncode({
            'content': [
              {
                'id': 'veh-uuid-1',
                'userId': 'dealer-10',
                'financialEntityId': 'bank-20',
                'brand': 'Toyota',
                'model': 'Corolla Cross',
                'manufactureYear': 2025,
                'condition': 'NEW',
                'priceAmount': 28900.0,
                'currency': 'USD',
                'status': 'ACTIVE',
                'images': ['https://cdn.example.com/1.jpg'],
                'inspectionVerified': true,
                'createdAt': '2026-01-10T10:00:00Z',
              },
            ],
            'number': 0,
            'size': 10,
            'totalElements': 1,
            'totalPages': 1,
            'first': true,
            'last': true,
          }),
          200,
        );
      });

      final repo = CatalogRepositoryImpl(
        remoteDataSource: CatalogRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _EmptyTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = SearchVehiclesUseCase(repository: repo);
      final result = await useCase(
        brand: 'Toyota',
        condition: VehicleCondition.newVehicle,
      );

      expect(result, isA<Success<PaginatedResponse<Vehicle>>>());
      final page = (result as Success<PaginatedResponse<Vehicle>>).value;
      expect(page.content, hasLength(1));
      expect(page.content.first.brand, 'Toyota');
      expect(page.content.first.inspectionVerified, isTrue);
    });

    test('GetVehicleDetailsUseCase emits VehicleViewedEvent', () async {
      final bus = InMemoryDomainEventBus();
      final events = <VehicleViewedEvent>[];
      final sub = bus.on<VehicleViewedEvent>().listen(events.add);

      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/vehicles/veh-uuid-1');
        return http.Response(
          jsonEncode({
            'id': 'veh-uuid-1',
            'userId': 'dealer-10',
            'financialEntityId': 'bank-20',
            'brand': 'Mazda',
            'model': 'CX-5',
            'manufactureYear': 2025,
            'condition': 'NEW',
            'priceAmount': 32000.0,
            'currency': 'USD',
            'status': 'ACTIVE',
            'images': [],
            'inspectionVerified': false,
            'createdAt': '2026-01-10T10:00:00Z',
          }),
          200,
        );
      });

      final repo = CatalogRepositoryImpl(
        remoteDataSource: CatalogRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _EmptyTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = GetVehicleDetailsUseCase(repository: repo, eventBus: bus);
      final result = await useCase('veh-uuid-1');
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<Vehicle>>());
      expect(events, hasLength(1));
      expect(events.first.brand, 'Mazda');

      await sub.cancel();
      await bus.dispose();
    });

    test('GetVehicleDetailsUseCase rejects blank vehicle ID', () async {
      final bus = InMemoryDomainEventBus();
      final mockClient = MockClient(
        (_) async => throw StateError('Network should not be called'),
      );
      final repo = CatalogRepositoryImpl(
        remoteDataSource: CatalogRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _EmptyTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = GetVehicleDetailsUseCase(repository: repo, eventBus: bus);
      final result = await useCase('   ');
      expect(result, isA<Err<Vehicle>>());
      expect((result as Err<Vehicle>).failure, isA<ValidationFailure>());
      await bus.dispose();
    });
  });
}
