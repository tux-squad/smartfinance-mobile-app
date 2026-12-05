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
import 'package:smartfinance_mobile_app/features/crm/application/use_cases/crm_use_cases.dart';
import 'package:smartfinance_mobile_app/features/crm/domain/entities/crm_entities.dart';
import 'package:smartfinance_mobile_app/features/crm/domain/events/crm_domain_events.dart';
import 'package:smartfinance_mobile_app/features/crm/infrastructure/datasources/crm_remote_datasource.dart';
import 'package:smartfinance_mobile_app/features/crm/infrastructure/repositories/crm_repository_impl.dart';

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
  group('CRM Application & Infrastructure Layers', () {
    late InMemoryDomainEventBus eventBus;
    late _StubTokenStorage tokenStorage;

    setUp(() {
      eventBus = InMemoryDomainEventBus();
      tokenStorage = _StubTokenStorage();
    });

    tearDown(() async {
      await eventBus.dispose();
    });

    test('ScheduleTestDriveUseCase schedules booking and emits event',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/test-drives');
        expect(request.method, 'POST');
        return http.Response(
          jsonEncode({
            'id': 'td-1',
            'buyerUserId': '101',
            'vehicleId': 'veh-1',
            'dealershipId': 'dealer-1',
            'scheduledDateTime': '2026-06-15T10:00:00',
            'status': 'SCHEDULED',
            'notes': 'Morning slot',
          }),
          201,
        );
      });

      final repo = CrmRepositoryImpl(
        remoteDataSource: CrmRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final events = <TestDriveScheduledEvent>[];
      final sub = eventBus.on<TestDriveScheduledEvent>().listen(events.add);

      final useCase = ScheduleTestDriveUseCase(
        repository: repo,
        eventBus: eventBus,
      );
      final result = await useCase(
        ScheduleTestDriveCommand(
          vehicleId: 'veh-1',
          dealershipId: 'dealer-1',
          scheduledDateTime: DateTime(2026, 6, 15, 10),
          notes: 'Morning slot',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<TestDrive>>());
      expect(events, hasLength(1));
      expect(events.first.testDriveId, 'td-1');

      await sub.cancel();
    });

    test('CancelTestDriveUseCase deletes booking and emits cancelled event',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/test-drives/td-1');
        expect(request.method, 'DELETE');
        return http.Response('', 204);
      });

      final repo = CrmRepositoryImpl(
        remoteDataSource: CrmRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final events = <TestDriveCancelledEvent>[];
      final sub = eventBus.on<TestDriveCancelledEvent>().listen(events.add);

      final useCase = CancelTestDriveUseCase(
        repository: repo,
        eventBus: eventBus,
      );
      final result = await useCase('td-1');
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<void>>());
      expect(events, hasLength(1));
      expect(events.first.testDriveId, 'td-1');

      await sub.cancel();
    });

    test('CreateProspectUseCase rejects invalid email before network call',
        () async {
      final mockClient = MockClient(
        (_) async => throw StateError('Network should not be called'),
      );
      final repo = CrmRepositoryImpl(
        remoteDataSource: CrmRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = CreateProspectUseCase(
        repository: repo,
        eventBus: eventBus,
      );
      final result = await useCase(
        const CreateProspectCommand(
          fullName: 'Juan Perez',
          email: 'bad-email',
          phone: '999888777',
          interestedVehicleId: 'veh-1',
        ),
      );

      expect(result, isA<Err<Prospect>>());
      expect((result as Err<Prospect>).failure, isA<ValidationFailure>());
    });
  });
}
