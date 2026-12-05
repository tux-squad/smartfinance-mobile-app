import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:smartfinance_mobile_app/core/config/app_config.dart';
import 'package:smartfinance_mobile_app/core/domain/failures/failure.dart';
import 'package:smartfinance_mobile_app/core/domain/result/result.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/network/api_client.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/storage/token_storage.dart';
import 'package:smartfinance_mobile_app/features/analytics/application/use_cases/analytics_use_cases.dart';
import 'package:smartfinance_mobile_app/features/analytics/domain/entities/analytics_entities.dart';
import 'package:smartfinance_mobile_app/features/analytics/infrastructure/datasources/analytics_remote_datasource.dart';
import 'package:smartfinance_mobile_app/features/analytics/infrastructure/repositories/analytics_repository_impl.dart';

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

void main() {
  group('Analytics Application & Infrastructure Layers', () {
    test('GetExchangeRateUseCase fetches public FX rate', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/exchange-rate');
        expect(request.headers.containsKey('Authorization'), isFalse);
        return http.Response(
          jsonEncode({
            'baseCurrency': 'USD',
            'targetCurrency': 'PEN',
            'buyRate': 3.72,
            'sellRate': 3.74,
            'effectiveRate': 3.73,
            'source': 'SUNAT',
            'date': '2026-12-05',
            'fetchedAt': '2026-12-05T09:00:00Z',
          }),
          200,
        );
      });

      final repo = AnalyticsRepositoryImpl(
        remoteDataSource: AnalyticsRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _EmptyTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = GetExchangeRateUseCase(repository: repo);
      final result = await useCase();

      expect(result, isA<Success<ExchangeRate>>());
      final rate = (result as Success<ExchangeRate>).value;
      expect(rate.effectiveRate, 3.73);
      expect(rate.source, 'SUNAT');
    });

    test('IngestExperimentEventUseCase forces platform MOBILE', () async {
      Map<String, dynamic>? capturedBody;
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/experiments/events');
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({'status': 'accepted', 'eventId': 'evt-1'}),
          202,
        );
      });

      final repo = AnalyticsRepositoryImpl(
        remoteDataSource: AnalyticsRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _EmptyTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = IngestExperimentEventUseCase(repository: repo);
      final result = await useCase(
        const IngestExperimentEventCommand(
          eventId: 'evt-1',
          experimentCode: 'EX01',
          variant: 'VARIANT_A',
          participantId: 'part-1',
          eventName: 'simulation_completed',
        ),
      );

      expect(result, isA<Success<String>>());
      expect(capturedBody?['platform'], 'MOBILE');
    });

    test('AssignExperimentVariantUseCase rejects empty identifiers', () async {
      final mockClient = MockClient(
        (_) async => throw StateError('Network should not be called'),
      );
      final repo = AnalyticsRepositoryImpl(
        remoteDataSource: AnalyticsRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _EmptyTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = AssignExperimentVariantUseCase(repository: repo);
      final result = await useCase(participantId: '', experimentCode: 'EX01');

      expect(result, isA<Err<ExperimentAssignment>>());
      expect(
        (result as Err<ExperimentAssignment>).failure,
        isA<ValidationFailure>(),
      );
    });
  });
}
