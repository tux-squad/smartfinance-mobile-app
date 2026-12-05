import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

/// Base contract for in-memory Domain Events across Bounded Contexts.
abstract class DomainEvent extends Equatable {
  DomainEvent({String? eventId, DateTime? occurredAt})
      : eventId = eventId ?? const Uuid().v4(),
        occurredAt = occurredAt ?? DateTime.now().toUtc();

  final String eventId;
  final DateTime occurredAt;

  @override
  List<Object?> get props => [eventId, occurredAt];
}

/// Port for publishing and subscribing to domain events.
abstract interface class DomainEventBus {
  void publish(DomainEvent event);

  Stream<T> on<T extends DomainEvent>();

  Future<void> dispose();
}

/// Broadcast-stream implementation of [DomainEventBus] for in-app decoupling.
class InMemoryDomainEventBus implements DomainEventBus {
  final StreamController<DomainEvent> _controller =
      StreamController<DomainEvent>.broadcast();

  @override
  void publish(DomainEvent event) {
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  @override
  Stream<T> on<T extends DomainEvent>() {
    return _controller.stream.where((event) => event is T).cast<T>();
  }

  @override
  Future<void> dispose() => _controller.close();
}
