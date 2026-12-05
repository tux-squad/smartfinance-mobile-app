import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_config.dart';
import '../../domain/events/domain_event.dart';
import '../../infrastructure/network/api_client.dart';
import '../../infrastructure/storage/token_storage.dart';

final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

final domainEventBusProvider = Provider<DomainEventBus>((ref) {
  final bus = InMemoryDomainEventBus();
  ref.onDispose(bus.dispose);
  return bus;
});

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => SecureTokenStorage(),
);

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(
    config: ref.watch(appConfigProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
  ref.onDispose(client.dispose);
  return client;
});
