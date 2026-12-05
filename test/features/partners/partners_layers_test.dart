import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:smartfinance_mobile_app/core/config/app_config.dart';
import 'package:smartfinance_mobile_app/core/domain/failures/failure.dart';
import 'package:smartfinance_mobile_app/core/domain/result/result.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/network/api_client.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/network/paginated_response.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/storage/token_storage.dart';
import 'package:smartfinance_mobile_app/features/partners/application/use_cases/partners_use_cases.dart';
import 'package:smartfinance_mobile_app/features/partners/domain/entities/partner_entities.dart';
import 'package:smartfinance_mobile_app/features/partners/infrastructure/datasources/partners_remote_datasource.dart';
import 'package:smartfinance_mobile_app/features/partners/infrastructure/repositories/partners_repository_impl.dart';

class _StubTokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}

  @override
  Future<String?> readAccessToken() async => 'buyer-token';

  @override
  Future<String?> readRefreshToken() async => 'buyer-refresh';

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}
}

void main() {
  group('Partners Application & Infrastructure Layers', () {
    test('GetDealershipsUseCase fetches public paginated dealerships',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/dealerships');
        expect(request.url.queryParameters['search'], 'Lima');
        expect(request.headers.containsKey('Authorization'), isFalse);

        return http.Response(
          jsonEncode({
            'content': [
              {
                'id': 'dealer-uuid-1',
                'ruc': '20123456789',
                'name': 'AutoLima Motors',
                'address': 'Av. Javier Prado 123',
                'rucVerified': true,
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

      final repo = PartnersRepositoryImpl(
        remoteDataSource: PartnersRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _StubTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = GetDealershipsUseCase(repository: repo);
      final result = await useCase(search: 'Lima');

      expect(result, isA<Success<PaginatedResponse<Dealership>>>());
      final page = (result as Success<PaginatedResponse<Dealership>>).value;
      expect(page.content.first.name, 'AutoLima Motors');
      expect(page.content.first.rucVerified, isTrue);
    });

    test('GetFinancialEntitiesUseCase fetches banks with rate benchmarks',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/financial-entities');
        expect(request.headers['Authorization'], 'Bearer buyer-token');

        return http.Response(
          jsonEncode([
            {
              'id': 'bank-uuid-1',
              'ruc': '20100047218',
              'name': 'BCP Vehicular',
              'rateBenchmarks': [
                {
                  'rateType': 'TEA_MIN',
                  'annualRate': 11.5,
                  'currency': 'PEN',
                  'sourceLabel': 'SBS',
                },
              ],
            },
          ]),
          200,
        );
      });

      final repo = PartnersRepositoryImpl(
        remoteDataSource: PartnersRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _StubTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = GetFinancialEntitiesUseCase(repository: repo);
      final result = await useCase();

      expect(result, isA<Success<List<FinancialEntity>>>());
      final entities = (result as Success<List<FinancialEntity>>).value;
      expect(entities, hasLength(1));
      expect(entities.first.rateBenchmarks.first.annualRate, 11.5);
    });

    test('GetDealershipDetailsUseCase rejects blank dealership ID', () async {
      final mockClient = MockClient(
        (_) async => throw StateError('Network should not be called'),
      );
      final repo = PartnersRepositoryImpl(
        remoteDataSource: PartnersRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _StubTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = GetDealershipDetailsUseCase(repository: repo);
      final result = await useCase('');
      expect(result, isA<Err<Dealership>>());
      expect((result as Err<Dealership>).failure, isA<ValidationFailure>());
    });
  });
}
