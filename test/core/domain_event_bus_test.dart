import 'package:flutter_test/flutter_test.dart';

import 'package:smartfinance_mobile_app/core/domain/events/domain_event.dart';

final class _SampleEvent extends DomainEvent {
  _SampleEvent(this.payload);

  final String payload;

  @override
  List<Object?> get props => [...super.props, payload];
}

void main() {
  test('InMemoryDomainEventBus delivers typed domain events to subscribers',
      () async {
    final bus = InMemoryDomainEventBus();
    final received = <_SampleEvent>[];
    final sub = bus.on<_SampleEvent>().listen(received.add);

    final event = _SampleEvent('simulation-created');
    bus.publish(event);
    await Future<void>.delayed(Duration.zero);

    expect(received, hasLength(1));
    expect(received.first.payload, 'simulation-created');

    await sub.cancel();
    await bus.dispose();
  });
}
