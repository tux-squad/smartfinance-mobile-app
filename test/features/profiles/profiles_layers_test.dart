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
import 'package:smartfinance_mobile_app/features/profiles/application/use_cases/lookup_reniec_dni_use_case.dart';
import 'package:smartfinance_mobile_app/features/profiles/application/use_cases/profile_use_cases.dart';
import 'package:smartfinance_mobile_app/features/profiles/domain/entities/customer_profile.dart';
import 'package:smartfinance_mobile_app/features/profiles/domain/events/profile_domain_events.dart';
import 'package:smartfinance_mobile_app/features/profiles/domain/value_objects/profile_value_objects.dart';
import 'package:smartfinance_mobile_app/features/profiles/infrastructure/datasources/profiles_remote_datasource.dart';
import 'package:smartfinance_mobile_app/features/profiles/infrastructure/repositories/profiles_repository_impl.dart';

class _FakeTokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}

  @override
  Future<String?> readAccessToken() async => 'user-jwt-token';

  @override
  Future<String?> readRefreshToken() async => 'user-refresh-token';

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}
}

void main() {
  group('Profiles Value Objects', () {
    test('NationalId validates 8-20 alphanumeric chars', () {
      expect(NationalId.create('1234567'), isA<Err<NationalId>>());
      expect(NationalId.create('70123456'), isA<Success<NationalId>>());
    });

    test('MonthlyIncome validates non-negative amount and 3-char currency', () {
      expect(
        MonthlyIncome.create(amount: -10, currency: 'PEN'),
        isA<Err<MonthlyIncome>>(),
      );
      final valid = MonthlyIncome.create(amount: 5200, currency: 'pen');
      expect(valid, isA<Success<MonthlyIncome>>());
      expect((valid as Success<MonthlyIncome>).value.currency, 'PEN');
    });
  });

  group('Profiles Application & Infrastructure Layers', () {
    late InMemoryDomainEventBus eventBus;
    late _FakeTokenStorage tokenStorage;

    setUp(() {
      eventBus = InMemoryDomainEventBus();
      tokenStorage = _FakeTokenStorage();
    });

    tearDown(() async {
      await eventBus.dispose();
    });

    test('UpdateProfileUseCase updates profile and emits ProfileUpdatedEvent',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/api/v1/profiles/prof-uuid-1');
        expect(request.headers['Authorization'], 'Bearer user-jwt-token');
        return http.Response(
          jsonEncode({
            'id': 'prof-uuid-1',
            'userId': '101',
            'email': 'buyer@example.com',
            'nationalId': '70123456',
            'fullLegalNames': 'Juan Perez',
            'dateOfBirth': '1995-03-10',
            'phoneCountryCode': '+51',
            'mobilePhone': '999888777',
            'monthlyIncomeAmount': 6500.0,
            'monthlyIncomeCurrency': 'PEN',
            'employmentStatus': 'EMPLOYED',
          }),
          200,
        );
      });

      final repo = ProfilesRepositoryImpl(
        remoteDataSource: ProfilesRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final events = <ProfileUpdatedEvent>[];
      final sub = eventBus.on<ProfileUpdatedEvent>().listen(events.add);

      final useCase = UpdateProfileUseCase(
        repository: repo,
        eventBus: eventBus,
      );

      final result = await useCase(
        profileId: 'prof-uuid-1',
        email: 'buyer@example.com',
        nationalId: '70123456',
        fullLegalNames: 'Juan Perez',
        dateOfBirth: DateTime(1995, 3, 10),
        phoneCountryCode: '+51',
        mobilePhone: '999888777',
        monthlyIncomeAmount: 6500.0,
        monthlyIncomeCurrency: 'PEN',
        employmentStatus: 'EMPLOYED',
      );
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<CustomerProfile>>());
      expect(events, hasLength(1));
      expect(events.first.monthlyIncomeAmount, 6500.0);

      await sub.cancel();
    });

    test('LookupReniecDniUseCase uses onboardingToken when provided', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/profiles/reniec/dni/70123456');
        expect(request.headers['Authorization'], 'Bearer scoped-onboarding');
        return http.Response(
          jsonEncode({
            'dni': '70123456',
            'verificationDigit': '9',
            'firstNames': 'JUAN',
            'paternalSurname': 'PEREZ',
            'maternalSurname': 'LOPEZ',
            'fullLegalName': 'JUAN PEREZ LOPEZ',
            'department': 'LIMA',
            'province': 'LIMA',
            'district': 'MIRAFLORES',
            'address': 'AV LARCO 123',
            'fullAddress': 'AV LARCO 123, MIRAFLORES',
            'ubigeoReniec': '140115',
            'ubigeoSunat': '150122',
            'ubigeo': ['15', '01', '22'],
          }),
          200,
        );
      });

      final repo = ProfilesRepositoryImpl(
        remoteDataSource: ProfilesRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = LookupReniecDniUseCase(repository: repo);
      final result = await useCase(
        '70123456',
        onboardingToken: 'scoped-onboarding',
      );

      expect(result, isA<Success<ReniecDniInfo>>());
      final info = (result as Success<ReniecDniInfo>).value;
      expect(info.fullLegalName, 'JUAN PEREZ LOPEZ');
      expect(info.district, 'MIRAFLORES');
    });

    test('LookupReniecDniUseCase rejects invalid DNI before network call',
        () async {
      final mockClient = MockClient(
        (_) async => throw StateError('Network should not be called'),
      );

      final repo = ProfilesRepositoryImpl(
        remoteDataSource: ProfilesRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
      );

      final useCase = LookupReniecDniUseCase(repository: repo);
      final result = await useCase('123');

      expect(result, isA<Err<ReniecDniInfo>>());
      expect((result as Err<ReniecDniInfo>).failure, isA<ValidationFailure>());
    });
  });
}
