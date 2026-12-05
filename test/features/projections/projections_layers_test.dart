import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:smartfinance_mobile_app/core/config/app_config.dart';
import 'package:smartfinance_mobile_app/core/domain/failures/failure.dart';
import 'package:smartfinance_mobile_app/core/domain/result/result.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/network/api_client.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/storage/token_storage.dart';
import 'package:smartfinance_mobile_app/features/projections/application/use_cases/projections_use_cases.dart';
import 'package:smartfinance_mobile_app/features/projections/domain/entities/depreciation_entities.dart';
import 'package:smartfinance_mobile_app/features/projections/infrastructure/datasources/projections_remote_datasource.dart';
import 'package:smartfinance_mobile_app/features/projections/infrastructure/repositories/projections_repository_impl.dart';

class _StubTokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}

  @override
  Future<String?> readAccessToken() async => 'buyer-jwt';

  @override
  Future<String?> readRefreshToken() async => 'buyer-refresh';

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}
}

void main() {
  group('Projections Application & Infrastructure Layers', () {
    test('GetPublicVehicleDepreciationUseCase fetches public 3-year summary',
        () async {
      final mockClient = MockClient((request) async {
        expect(
          request.url.path,
          '/api/v1/depreciation-projections/public/vehicle/veh-1',
        );
        expect(request.headers.containsKey('Authorization'), isFalse);
        return http.Response(
          jsonEncode({
            'vehicleId': 'veh-1',
            'available': true,
            'currency': 'USD',
            'initialVehiclePriceAmount': 28000.0,
            'annualDepreciationRate': 12.0,
            'projectedValue3YearsAmount': 19081.0,
          }),
          200,
        );
      });

      final repo = ProjectionsRepositoryImpl(
        remoteDataSource: ProjectionsRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _StubTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = GetPublicVehicleDepreciationUseCase(repository: repo);
      final result = await useCase('veh-1');

      expect(result, isA<Success<VehicleDepreciationSummary>>());
      final summary = (result as Success<VehicleDepreciationSummary>).value;
      expect(summary.available, isTrue);
      expect(summary.projectedValue3YearsAmount, 19081.0);
    });

    test('CalculateDepreciationProjectionUseCase posts and parses projection',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/depreciation-projections');
        expect(request.method, 'POST');
        return http.Response(
          jsonEncode({
            'id': 'proj-1',
            'vehicleId': 'veh-1',
            'simulationId': 'sim-1',
            'currency': 'USD',
            'initialVehiclePriceAmount': 28000.0,
            'manufactureYear': 2025,
            'motorizationType': 'HYBRID',
            'annualDepreciationRate': 10.5,
            'projectedValue2YearsAmount': 22428.0,
            'projectedValue3YearsAmount': 20073.0,
            'projectedValue5YearsAmount': 16080.0,
            'balloonPaymentAmount': 7000.0,
            'recommendedAction': 'REFINANCE_OR_TRADE_IN',
          }),
          201,
        );
      });

      final repo = ProjectionsRepositoryImpl(
        remoteDataSource: ProjectionsRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _StubTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = CalculateDepreciationProjectionUseCase(repository: repo);
      final result = await useCase(
        const CalculateDepreciationCommand(
          vehicleId: 'veh-1',
          simulationId: 'sim-1',
          initialVehiclePriceAmount: 28000.0,
          currency: 'USD',
          manufactureYear: 2025,
          motorizationType: 'HYBRID',
          balloonPaymentAmount: 7000.0,
        ),
      );

      expect(result, isA<Success<DepreciationProjection>>());
      final proj = (result as Success<DepreciationProjection>).value;
      expect(proj.projectedValue5YearsAmount, 16080.0);
    });

    test('CalculateDepreciationProjectionUseCase rejects invalid year',
        () async {
      final mockClient = MockClient(
        (_) async => throw StateError('Network should not be called'),
      );
      final repo = ProjectionsRepositoryImpl(
        remoteDataSource: ProjectionsRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _StubTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = CalculateDepreciationProjectionUseCase(repository: repo);
      final result = await useCase(
        const CalculateDepreciationCommand(
          vehicleId: 'veh-1',
          simulationId: 'sim-1',
          initialVehiclePriceAmount: 28000.0,
          currency: 'USD',
          manufactureYear: 1850,
          motorizationType: 'GASOLINE',
          balloonPaymentAmount: 0,
        ),
      );

      expect(result, isA<Err<DepreciationProjection>>());
      expect(
        (result as Err<DepreciationProjection>).failure,
        isA<ValidationFailure>(),
      );
    });
  });
}
