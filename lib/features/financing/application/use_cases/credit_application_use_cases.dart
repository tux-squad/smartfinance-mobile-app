import '../../../../core/domain/events/domain_event.dart';
import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../domain/entities/financing_entities.dart';
import '../../domain/events/financing_domain_events.dart';
import '../../domain/repositories/financing_repository.dart';
import '../../domain/value_objects/financing_value_objects.dart';

/// Converts a saved simulation into a credit application.
class ApplyFromSimulationUseCase {
  const ApplyFromSimulationUseCase({
    required this._repository,
    required this._eventBus,
  });

  final FinancingRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<CreditApplication>> call(
    String simulationId, {
    String? financialEntityId,
    bool? sandbox,
  }) async {
    final trimmed = simulationId.trim();
    if (trimmed.isEmpty) {
      return const Err(
        ValidationFailure(message: 'Simulation ID is required.'),
      );
    }

    final result = await _repository.applyFromSimulation(
      trimmed,
      financialEntityId: financialEntityId,
      sandbox: sandbox,
    );

    if (result case Success<CreditApplication>(value: final application)) {
      _eventBus.publish(
        CreditApplicationSubmittedEvent(
          applicationId: application.id,
          vehicleId: application.vehicleId,
          financialEntityId: application.financialEntityId,
          simulationId: application.simulationId,
        ),
      );
    }

    return result;
  }
}

/// Submits a direct buyer credit application and publishes an event.
class SubmitCreditApplicationUseCase {
  const SubmitCreditApplicationUseCase({
    required this._repository,
    required this._eventBus,
  });

  final FinancingRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<CreditApplication>> call(
    CreateCreditApplicationCommand command,
  ) async {
    if (command.requestedAmount < 0.01) {
      return const Err(
        ValidationFailure(message: 'Requested amount must be at least 0.01.'),
      );
    }
    if (command.monthlyIncome < 0.01) {
      return const Err(
        ValidationFailure(message: 'Monthly income must be at least 0.01.'),
      );
    }
    if (command.currency.trim().length != 3) {
      return const Err(
        ValidationFailure(message: 'Currency must be a 3-letter ISO code.'),
      );
    }
    if (LoanTermMonths.create(command.termMonths, maxMonths: 120)
        case Err<LoanTermMonths>(:final failure)) {
      return Err(failure);
    }

    final result = await _repository.submitCreditApplication(command);
    if (result case Success<CreditApplication>(value: final application)) {
      _eventBus.publish(
        CreditApplicationSubmittedEvent(
          applicationId: application.id,
          vehicleId: application.vehicleId,
          financialEntityId: application.financialEntityId,
          simulationId: application.simulationId,
        ),
      );
    }

    return result;
  }
}

/// Lists all credit applications belonging to the authenticated buyer.
class GetMyCreditApplicationsUseCase {
  const GetMyCreditApplicationsUseCase({required this._repository});

  final FinancingRepository _repository;

  Future<Result<List<CreditApplication>>> call() =>
      _repository.getMyCreditApplications();
}

/// Fetches a single credit application by ID.
class GetCreditApplicationDetailsUseCase {
  const GetCreditApplicationDetailsUseCase({required this._repository});

  final FinancingRepository _repository;

  Future<Result<CreditApplication>> call(String applicationId) {
    final trimmed = applicationId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Credit application ID is required.'),
        ),
      );
    }
    return _repository.getCreditApplicationById(trimmed);
  }
}
