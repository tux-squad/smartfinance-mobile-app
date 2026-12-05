import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:smartfinance_mobile_app/core/config/app_config.dart';
import 'package:smartfinance_mobile_app/core/domain/events/domain_event.dart';
import 'package:smartfinance_mobile_app/core/domain/failures/failure.dart';
import 'package:smartfinance_mobile_app/core/domain/result/result.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/network/api_client.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/storage/token_storage.dart';
import 'package:smartfinance_mobile_app/features/scoring/application/use_cases/scoring_use_cases.dart';
import 'package:smartfinance_mobile_app/features/scoring/domain/entities/scoring_entities.dart';
import 'package:smartfinance_mobile_app/features/scoring/domain/events/scoring_domain_events.dart';
import 'package:smartfinance_mobile_app/features/scoring/infrastructure/datasources/scoring_remote_datasource.dart';
import 'package:smartfinance_mobile_app/features/scoring/infrastructure/repositories/scoring_repository_impl.dart';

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
  group('Scoring Application & Infrastructure Layers', () {
    late InMemoryDomainEventBus eventBus;
    late _StubTokenStorage tokenStorage;

    setUp(() {
      eventBus = InMemoryDomainEventBus();
      tokenStorage = _StubTokenStorage();
    });

    tearDown(() async {
      await eventBus.dispose();
    });

    test('GetPreloadedPreEvaluationUseCase parses score and emits event',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/credit-scores/pre-evaluate');
        expect(request.method, 'GET');
        return http.Response(
          jsonEncode({
            'preloadedFromProfile': true,
            'nationalId': '70123456',
            'currency': 'PEN',
            'monthlyIncome': 6500.0,
            'monthlyDebts': 500.0,
            'recommendedInstallment': 1800.0,
            'maxBorrowingCapacity': 55000.0,
            'dtiRatio': 0.28,
            'numericScore': 760,
            'riskTier': 'LOW_RISK',
            'overIndebted': false,
          }),
          200,
        );
      });

      final repo = ScoringRepositoryImpl(
        remoteDataSource: ScoringRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final events = <PreEvaluationCompletedEvent>[];
      final sub = eventBus.on<PreEvaluationCompletedEvent>().listen(events.add);

      final useCase = GetPreloadedPreEvaluationUseCase(
        repository: repo,
        eventBus: eventBus,
      );
      final result = await useCase();
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<CreditScorePreEvaluation>>());
      final preEval = (result as Success<CreditScorePreEvaluation>).value;
      expect(preEval.numericScore, 760);
      expect(preEval.riskTier, RiskTier.lowRisk);
      expect(events, hasLength(1));

      await sub.cancel();
    });

    test('EvaluateCreditScoreUseCase posts score and emits event', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/credit-scores');
        expect(request.method, 'POST');
        return http.Response(
          jsonEncode({
            'id': 'score-uuid-1',
            'profileId': 'prof-1',
            'simulationId': 'sim-1',
            'currency': 'PEN',
            'monthlyIncomeAmount': 6500.0,
            'projectedMonthlyInstallmentAmount': 1200.0,
            'dtiRatio': 0.18,
            'riskTier': 'LOW_RISK',
            'rateAdjustment': -0.5,
            'status': 'APPROVED',
            'assessmentNotes': 'Strong DTI profile',
          }),
          201,
        );
      });

      final repo = ScoringRepositoryImpl(
        remoteDataSource: ScoringRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final events = <CreditScoreEvaluatedEvent>[];
      final sub = eventBus.on<CreditScoreEvaluatedEvent>().listen(events.add);

      final useCase = EvaluateCreditScoreUseCase(
        repository: repo,
        eventBus: eventBus,
      );
      final result = await useCase(
        const EvaluateCreditScoreCommand(
          profileId: 'prof-1',
          simulationId: 'sim-1',
          monthlyIncomeAmount: 6500.0,
          projectedMonthlyInstallmentAmount: 1200.0,
          currency: 'PEN',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<CreditScore>>());
      expect(events, hasLength(1));
      expect(events.first.creditScoreId, 'score-uuid-1');

      await sub.cancel();
    });

    test('RunCustomPreEvaluationUseCase rejects invalid termMonths', () async {
      final mockClient = MockClient(
        (_) async => throw StateError('Network should not be called'),
      );
      final repo = ScoringRepositoryImpl(
        remoteDataSource: ScoringRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = RunCustomPreEvaluationUseCase(
        repository: repo,
        eventBus: eventBus,
      );
      final result = await useCase(const PreEvaluateCommand(termMonths: 150));

      expect(result, isA<Err<CreditScorePreEvaluation>>());
      expect(
        (result as Err<CreditScorePreEvaluation>).failure,
        isA<ValidationFailure>(),
      );
    });
  });
}
