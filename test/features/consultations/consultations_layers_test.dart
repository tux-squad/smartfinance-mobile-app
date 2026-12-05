import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:smartfinance_mobile_app/core/config/app_config.dart';
import 'package:smartfinance_mobile_app/core/domain/failures/failure.dart';
import 'package:smartfinance_mobile_app/core/domain/result/result.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/network/api_client.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/storage/token_storage.dart';
import 'package:smartfinance_mobile_app/features/catalog/domain/entities/vehicle.dart';
import 'package:smartfinance_mobile_app/features/consultations/application/use_cases/consultations_use_cases.dart';
import 'package:smartfinance_mobile_app/features/consultations/domain/entities/ai_consultation.dart';
import 'package:smartfinance_mobile_app/features/consultations/infrastructure/datasources/consultations_remote_datasource.dart';
import 'package:smartfinance_mobile_app/features/consultations/infrastructure/repositories/consultations_repository_impl.dart';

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
  group('Consultations Application & Infrastructure Layers', () {
    test('AskAiConsultationUseCase posts prompt and parses recommendation',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/ai/consultations');
        expect(request.method, 'POST');
        return http.Response(
          jsonEncode({
            'id': 'cons-1',
            'userId': '101',
            'prompt': 'What SUV fits a 6000 PEN monthly income?',
            'monthlyIncome': 6000.0,
            'currency': 'PEN',
            'recommendationText': 'Consider a compact hybrid SUV.',
            'recommendedVehicleCategory': 'COMPACT_SUV',
            'estimatedMaxMonthlyFee': 1800.0,
            'createdAt': '2026-05-01T10:00:00Z',
          }),
          201,
        );
      });

      final repo = ConsultationsRepositoryImpl(
        remoteDataSource: ConsultationsRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _StubTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = AskAiConsultationUseCase(repository: repo);
      final result = await useCase(
        const AskAiConsultationCommand(
          prompt: 'What SUV fits a 6000 PEN monthly income?',
          monthlyIncome: 6000.0,
          currency: 'pen',
        ),
      );

      expect(result, isA<Success<AiConsultation>>());
      final cons = (result as Success<AiConsultation>).value;
      expect(cons.recommendedVehicleCategory, 'COMPACT_SUV');
      expect(cons.estimatedMaxMonthlyFee, 1800.0);
    });

    test('GetRecommendedVehiclesUseCase parses recommended Vehicle list',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/ai/consultations/recommendations');
        return http.Response(
          jsonEncode([
            {
              'id': 'veh-1',
              'userId': 'dealer-1',
              'financialEntityId': 'bank-1',
              'brand': 'Toyota',
              'model': 'Yaris Cross',
              'manufactureYear': 2025,
              'condition': 'NEW',
              'priceAmount': 24500.0,
              'currency': 'USD',
              'status': 'ACTIVE',
              'images': [],
              'inspectionVerified': true,
              'createdAt': '2026-01-01T00:00:00Z',
            },
          ]),
          200,
        );
      });

      final repo = ConsultationsRepositoryImpl(
        remoteDataSource: ConsultationsRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _StubTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = GetRecommendedVehiclesUseCase(repository: repo);
      final result = await useCase();

      expect(result, isA<Success<List<Vehicle>>>());
      expect((result as Success<List<Vehicle>>).value.first.model, 'Yaris Cross');
    });

    test('AskAiConsultationUseCase rejects empty prompt', () async {
      final mockClient = MockClient(
        (_) async => throw StateError('Network should not be called'),
      );
      final repo = ConsultationsRepositoryImpl(
        remoteDataSource: ConsultationsRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: _StubTokenStorage(),
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = AskAiConsultationUseCase(repository: repo);
      final result = await useCase(const AskAiConsultationCommand(prompt: '  '));

      expect(result, isA<Err<AiConsultation>>());
      expect((result as Err<AiConsultation>).failure, isA<ValidationFailure>());
    });
  });
}
