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
import 'package:smartfinance_mobile_app/features/financing/application/use_cases/credit_application_use_cases.dart';
import 'package:smartfinance_mobile_app/features/financing/application/use_cases/simulation_use_cases.dart';
import 'package:smartfinance_mobile_app/features/financing/domain/entities/financing_entities.dart';
import 'package:smartfinance_mobile_app/features/financing/domain/events/financing_domain_events.dart';
import 'package:smartfinance_mobile_app/features/financing/domain/value_objects/financing_value_objects.dart';
import 'package:smartfinance_mobile_app/features/financing/infrastructure/datasources/financing_remote_datasource.dart';
import 'package:smartfinance_mobile_app/features/financing/infrastructure/repositories/financing_repository_impl.dart';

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
  group('Financing Value Objects', () {
    test('LoanTermMonths and TeaRate enforce bounds', () {
      expect(LoanTermMonths.create(0), isA<Err<LoanTermMonths>>());
      expect(LoanTermMonths.create(36), isA<Success<LoanTermMonths>>());
      expect(TeaRate.create(105), isA<Err<TeaRate>>());
      expect(TeaRate.create(12.5), isA<Success<TeaRate>>());
    });
  });

  group('Financing Application & Infrastructure Layers', () {
    late InMemoryDomainEventBus eventBus;
    late _StubTokenStorage tokenStorage;

    setUp(() {
      eventBus = InMemoryDomainEventBus();
      tokenStorage = _StubTokenStorage();
    });

    tearDown(() async {
      await eventBus.dispose();
    });

    test('EstimateInstallmentUseCase calls public estimator endpoint',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/simulations/estimate');
        expect(request.headers.containsKey('Authorization'), isFalse);
        return http.Response(
          jsonEncode({
            'currency': 'USD',
            'vehiclePriceAmount': 25000.0,
            'downPaymentPercentage': 20.0,
            'downPaymentAmount': 5000.0,
            'financedAmount': 20000.0,
            'loanTermMonths': 36,
            'annualEffectiveRate': 12.0,
            'estimatedMonthlyInstallment': 664.29,
          }),
          200,
        );
      });

      final repo = FinancingRepositoryImpl(
        remoteDataSource: FinancingRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = EstimateInstallmentUseCase(repository: repo);
      final result = await useCase(
        vehiclePriceAmount: 25000,
        currency: 'usd',
        downPaymentPercentage: 20,
        loanTermMonths: 36,
        annualEffectiveRate: 12,
      );

      expect(result, isA<Success<InstallmentEstimate>>());
      final estimate = (result as Success<InstallmentEstimate>).value;
      expect(estimate.financedAmount, 20000.0);
      expect(estimate.estimatedMonthlyInstallment, 664.29);
    });

    test('CreateSimulationUseCase parses SBS metrics/schedule and emits event',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/simulations');
        expect(request.headers['Authorization'], 'Bearer buyer-jwt');
        return http.Response(
          jsonEncode({
            'id': 'sim-uuid-1',
            'title': 'Corolla 36m',
            'userId': '101',
            'vehicleId': 'veh-1',
            'financialEntityId': 'bank-1',
            'vehiclePriceAmount': 25000.0,
            'currency': 'USD',
            'downPaymentPercentage': 20.0,
            'balloonPaymentPercentage': 0.0,
            'annualEffectiveRate': 12.5,
            'loanTermMonths': 36,
            'gracePeriodType': 'NONE',
            'gracePeriodMonths': 0,
            'metrics': {
              'financedAmount': 20000.0,
              'downPaymentAmount': 5000.0,
              'balloonPaymentAmount': 0.0,
              'tcea': 14.2,
              'tir': 1.1,
              'van': 1850.0,
              'totalInterest': 4100.0,
              'totalAmount': 24100.0,
            },
            'paymentSchedule': [
              {
                'id': 'p-1',
                'periodNumber': 1,
                'dueDate': '2026-06-01',
                'daysInPeriod': 30,
                'currency': 'USD',
                'initialBalanceAmount': 20000.0,
                'interestPaymentAmount': 197.0,
                'principalAmortizationAmount': 470.0,
                'creditLifeInsuranceAmount': 10.0,
                'vehicleInsuranceAmount': 45.0,
                'totalInstallmentAmount': 722.0,
                'finalBalanceAmount': 19530.0,
                'graceType': 'NONE',
              },
            ],
            'createdAt': '2026-05-01T12:00:00Z',
          }),
          201,
        );
      });

      final repo = FinancingRepositoryImpl(
        remoteDataSource: FinancingRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final events = <SimulationCreatedEvent>[];
      final sub = eventBus.on<SimulationCreatedEvent>().listen(events.add);

      final useCase = CreateSimulationUseCase(
        repository: repo,
        eventBus: eventBus,
      );

      final result = await useCase(
        const CreateSimulationCommand(
          title: 'Corolla 36m',
          userId: '101',
          vehicleId: 'veh-1',
          financialEntityId: 'bank-1',
          vehiclePriceAmount: 25000.0,
          currency: 'USD',
          downPaymentPercentage: 20.0,
          balloonPaymentPercentage: 0.0,
          annualEffectiveRate: 12.5,
          loanTermMonths: 36,
          gracePeriodType: 'NONE',
          gracePeriodMonths: 0,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<CreditSimulation>>());
      final sim = (result as Success<CreditSimulation>).value;
      expect(sim.metrics.tcea, 14.2);
      expect(sim.paymentSchedule, hasLength(1));
      expect(events, hasLength(1));
      expect(events.first.simulationId, 'sim-uuid-1');

      await sub.cancel();
    });

    test('ApplyFromSimulationUseCase emits CreditApplicationSubmittedEvent',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/simulations/sim-uuid-1/apply');
        return http.Response(
          jsonEncode({
            'id': 'app-uuid-1',
            'applicantUserId': '101',
            'vehicleId': 'veh-1',
            'financialEntityId': 'bank-1',
            'simulationId': 'sim-uuid-1',
            'requestedAmount': 20000.0,
            'termMonths': 36,
            'monthlyIncome': 4500.0,
            'currency': 'USD',
            'employmentStatus': 'EMPLOYED',
            'status': 'PENDING',
            'sandbox': false,
            'createdAt': '2026-05-01T12:05:00Z',
          }),
          201,
        );
      });

      final repo = FinancingRepositoryImpl(
        remoteDataSource: FinancingRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final events = <CreditApplicationSubmittedEvent>[];
      final sub =
          eventBus.on<CreditApplicationSubmittedEvent>().listen(events.add);

      final useCase = ApplyFromSimulationUseCase(
        repository: repo,
        eventBus: eventBus,
      );
      final result = await useCase('sim-uuid-1');
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<CreditApplication>>());
      expect(events, hasLength(1));
      expect(events.first.applicationId, 'app-uuid-1');

      await sub.cancel();
    });

    test('EstimateInstallmentUseCase rejects invalid down payment > 90%',
        () async {
      final mockClient = MockClient(
        (_) async => throw StateError('Network should not be called'),
      );
      final repo = FinancingRepositoryImpl(
        remoteDataSource: FinancingRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = EstimateInstallmentUseCase(repository: repo);
      final result = await useCase(
        vehiclePriceAmount: 20000,
        currency: 'USD',
        downPaymentPercentage: 95,
        loanTermMonths: 24,
      );
      expect(result, isA<Err<InstallmentEstimate>>());
      expect(
        (result as Err<InstallmentEstimate>).failure,
        isA<ValidationFailure>(),
      );
    });
  });
}
