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
import 'package:smartfinance_mobile_app/features/iam/application/use_cases/onboarding_use_cases.dart';
import 'package:smartfinance_mobile_app/features/iam/application/use_cases/sign_in_use_case.dart';
import 'package:smartfinance_mobile_app/features/iam/domain/entities/auth_session.dart';
import 'package:smartfinance_mobile_app/features/iam/domain/events/iam_domain_events.dart';
import 'package:smartfinance_mobile_app/features/iam/domain/value_objects/iam_value_objects.dart';
import 'package:smartfinance_mobile_app/features/iam/infrastructure/datasources/iam_remote_datasource.dart';
import 'package:smartfinance_mobile_app/features/iam/infrastructure/dtos/iam_dtos.dart';
import 'package:smartfinance_mobile_app/features/iam/infrastructure/repositories/iam_repository_impl.dart';

class _InMemoryTokenStorage implements TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<String?> readAccessToken() async => _access;

  @override
  Future<String?> readRefreshToken() async => _refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    _access = null;
    _refresh = null;
  }
}

void main() {
  group('IAM Value Objects', () {
    test('EmailAddress normalizes and validates', () {
      final valid = EmailAddress.create(' Buyer@Example.COM ');
      expect(valid, isA<Success<EmailAddress>>());
      expect((valid as Success<EmailAddress>).value.value, 'buyer@example.com');

      final invalid = EmailAddress.create('not-an-email');
      expect(invalid, isA<Err<EmailAddress>>());
    });

    test('Password enforces 8-100 length', () {
      expect(Password.create('short'), isA<Err<Password>>());
      expect(Password.create('StrongPass123'), isA<Success<Password>>());
    });

    test('OtpCode enforces 6 digits', () {
      expect(OtpCode.create('12345'), isA<Err<OtpCode>>());
      expect(OtpCode.create('123456'), isA<Success<OtpCode>>());
    });

    test('DniNumber enforces 8 digits', () {
      expect(DniNumber.create('1234567'), isA<Err<DniNumber>>());
      expect(DniNumber.create('70123456'), isA<Success<DniNumber>>());
    });
  });

  group('IAM Infrastructure & Application Layers', () {
    late _InMemoryTokenStorage tokenStorage;
    late InMemoryDomainEventBus eventBus;

    setUp(() {
      tokenStorage = _InMemoryTokenStorage();
      eventBus = InMemoryDomainEventBus();
    });

    tearDown(() async {
      await eventBus.dispose();
    });

    test('SignInUseCase persists tokens and publishes UserAuthenticatedEvent',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/sessions');
        return http.Response(
          jsonEncode({
            'id': 101,
            'username': 'buyer@example.com',
            'token': 'jwt-access-123',
            'refreshToken': 'jwt-refresh-456',
            'roles': ['ROLE_USER'],
          }),
          200,
        );
      });

      final repo = IamRepositoryImpl(
        remoteDataSource: IamRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
        tokenStorage: tokenStorage,
      );

      final events = <UserAuthenticatedEvent>[];
      final sub = eventBus.on<UserAuthenticatedEvent>().listen(events.add);

      final useCase = SignInUseCase(repository: repo, eventBus: eventBus);
      final result = await useCase(
        email: 'buyer@example.com',
        password: 'Password123!',
      );
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<AuthSession>>());
      expect(await tokenStorage.readAccessToken(), 'jwt-access-123');
      expect(await tokenStorage.readRefreshToken(), 'jwt-refresh-456');
      expect(events, hasLength(1));
      expect(events.first.userId, 101);

      await sub.cancel();
    });

    test('CompleteBuyerOnboardingUseCase sends BUYER payload and emits events',
        () async {
      Map<String, dynamic>? capturedBody;
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/onboarding/complete');
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'id': 202,
            'username': 'newbuyer@example.com',
            'token': 'jwt-new-access',
            'refreshToken': 'jwt-new-refresh',
            'roles': ['ROLE_USER'],
          }),
          201,
        );
      });

      final repo = IamRepositoryImpl(
        remoteDataSource: IamRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
        tokenStorage: tokenStorage,
      );

      final onboarded = <BuyerOnboardedEvent>[];
      final sub = eventBus.on<BuyerOnboardedEvent>().listen(onboarded.add);

      final useCase = CompleteBuyerOnboardingUseCase(
        repository: repo,
        eventBus: eventBus,
      );

      final result = await useCase(
        email: 'newbuyer@example.com',
        password: 'Password123!',
        termsAccepted: true,
        verificationToken: 'verif-token-abc',
        dni: '70123456',
        dateOfBirth: DateTime(1998, 5, 14),
        phoneCountryCode: '+51',
        mobilePhone: '987654321',
        monthlyIncomeAmount: 4500.0,
        monthlyIncomeCurrency: 'pen',
        employmentStatus: 'EMPLOYED',
      );
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<AuthSession>>());
      expect(capturedBody?['accountType'], 'BUYER');
      expect(capturedBody?['dateOfBirth'], '1998-05-14');
      expect(capturedBody?['monthlyIncomeCurrency'], 'PEN');
      expect(onboarded, hasLength(1));
      expect(onboarded.first.userId, 202);

      await sub.cancel();
    });

    test('SignOutUseCase clears stored tokens and emits UserSignedOutEvent',
        () async {
      await tokenStorage.saveTokens(
        accessToken: 'active-token',
        refreshToken: 'active-refresh',
      );

      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/sessions/current');
        expect(request.headers['Authorization'], 'Bearer active-token');
        return http.Response(
          jsonEncode({'message': 'User signed out successfully'}),
          200,
        );
      });

      final repo = IamRepositoryImpl(
        remoteDataSource: IamRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
        tokenStorage: tokenStorage,
      );

      final signedOut = <UserSignedOutEvent>[];
      final sub = eventBus.on<UserSignedOutEvent>().listen(signedOut.add);

      final useCase = SignOutUseCase(repository: repo, eventBus: eventBus);
      final result = await useCase();
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success<void>>());
      expect(await tokenStorage.readAccessToken(), isNull);
      expect(signedOut, hasLength(1));

      await sub.cancel();
    });

    test('AuthenticatedUserDto throws FormatException on malformed JSON', () {
      expect(
        () => AuthenticatedUserDto.fromJson({'id': 'bad-type'}),
        throwsFormatException,
      );
    });

    test('SignInUseCase rejects invalid email before hitting network', () async {
      final mockClient = MockClient(
        (_) async => throw StateError('Network should not be called'),
      );

      final repo = IamRepositoryImpl(
        remoteDataSource: IamRemoteDataSource(
          apiClient: ApiClient(
            config: const AppConfig(apiBaseUrl: 'http://localhost:8080'),
            tokenStorage: tokenStorage,
            httpClient: mockClient,
          ),
        ),
        tokenStorage: tokenStorage,
      );

      final useCase = SignInUseCase(repository: repo, eventBus: eventBus);
      final result = await useCase(email: 'invalid', password: 'Password123!');

      expect(result, isA<Err<AuthSession>>());
      expect((result as Err<AuthSession>).failure, isA<ValidationFailure>());
    });
  });
}
