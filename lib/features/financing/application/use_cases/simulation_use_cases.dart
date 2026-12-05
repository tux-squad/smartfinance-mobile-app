import '../../../../core/domain/events/domain_event.dart';
import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../domain/entities/financing_entities.dart';
import '../../domain/events/financing_domain_events.dart';
import '../../domain/repositories/financing_repository.dart';
import '../../domain/value_objects/financing_value_objects.dart';

/// Computes a lightweight public monthly installment estimate.
class EstimateInstallmentUseCase {
  const EstimateInstallmentUseCase({required this._repository});

  final FinancingRepository _repository;

  Future<Result<InstallmentEstimate>> call({
    required double vehiclePriceAmount,
    required String currency,
    required double downPaymentPercentage,
    required int loanTermMonths,
    double? annualEffectiveRate,
  }) {
    if (vehiclePriceAmount < 0.01) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Vehicle price must be at least 0.01.'),
        ),
      );
    }
    final normalizedCurrency = currency.trim().toUpperCase();
    if (normalizedCurrency.length != 3) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Currency must be a 3-letter ISO code.'),
        ),
      );
    }
    if (DownPaymentPercentage.create(downPaymentPercentage, maxPercentage: 90)
        case Err<DownPaymentPercentage>(:final failure)) {
      return Future.value(Err(failure));
    }
    if (LoanTermMonths.create(loanTermMonths, maxMonths: 120)
        case Err<LoanTermMonths>(:final failure)) {
      return Future.value(Err(failure));
    }
    if (annualEffectiveRate != null) {
      if (TeaRate.create(annualEffectiveRate) case Err<TeaRate>(:final failure)) {
        return Future.value(Err(failure));
      }
    }

    return _repository.estimateInstallment(
      vehiclePriceAmount: vehiclePriceAmount,
      currency: normalizedCurrency,
      downPaymentPercentage: downPaymentPercentage,
      loanTermMonths: loanTermMonths,
      annualEffectiveRate: annualEffectiveRate,
    );
  }
}

/// Creates a full SBS credit simulation and publishes [SimulationCreatedEvent].
class CreateSimulationUseCase {
  const CreateSimulationUseCase({
    required this._repository,
    required this._eventBus,
  });

  final FinancingRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<CreditSimulation>> call(CreateSimulationCommand command) async {
    if (command.title.trim().isEmpty || command.title.trim().length > 100) {
      return const Err(
        ValidationFailure(
          message: 'Simulation title must be between 1 and 100 characters.',
        ),
      );
    }
    if (command.vehiclePriceAmount < 0.01) {
      return const Err(
        ValidationFailure(message: 'Vehicle price must be at least 0.01.'),
      );
    }
    if (command.currency.trim().length != 3) {
      return const Err(
        ValidationFailure(message: 'Currency must be a 3-letter ISO code.'),
      );
    }
    if (DownPaymentPercentage.create(command.downPaymentPercentage)
        case Err<DownPaymentPercentage>(:final failure)) {
      return Err(failure);
    }
    if (TeaRate.create(command.annualEffectiveRate)
        case Err<TeaRate>(:final failure)) {
      return Err(failure);
    }
    if (LoanTermMonths.create(command.loanTermMonths)
        case Err<LoanTermMonths>(:final failure)) {
      return Err(failure);
    }

    final result = await _repository.createSimulation(command);
    if (result case Success<CreditSimulation>(value: final simulation)) {
      _eventBus.publish(
        SimulationCreatedEvent(
          simulationId: simulation.id,
          vehicleId: simulation.vehicleId,
          financialEntityId: simulation.financialEntityId,
          financedAmount: simulation.metrics.financedAmount,
          currency: simulation.currency,
        ),
      );
    }
    return result;
  }
}

/// Lists saved simulations for the authenticated buyer.
class GetSimulationsUseCase {
  const GetSimulationsUseCase({required this._repository});

  final FinancingRepository _repository;

  Future<Result<PaginatedResponse<CreditSimulation>>> call({
    int page = 0,
    int size = 10,
  }) {
    if (page < 0 || size < 1 || size > 50) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Invalid pagination parameters.'),
        ),
      );
    }
    return _repository.getSimulations(page: page, size: size);
  }
}

/// Fetches a single simulation including its SBS payment schedule.
class GetSimulationDetailsUseCase {
  const GetSimulationDetailsUseCase({required this._repository});

  final FinancingRepository _repository;

  Future<Result<CreditSimulation>> call(String simulationId) {
    final trimmed = simulationId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Simulation ID is required.')),
      );
    }
    return _repository.getSimulationById(trimmed);
  }
}

/// Compares a saved simulation across multiple partner financial entities.
class GetMultiBankOffersUseCase {
  const GetMultiBankOffersUseCase({required this._repository});

  final FinancingRepository _repository;

  Future<Result<List<MultiBankOffer>>> call(String simulationId) {
    final trimmed = simulationId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Simulation ID is required.')),
      );
    }
    return _repository.getMultiBankOffers(trimmed);
  }
}

/// Updates buyer contact consent on a saved simulation.
class UpdateSimulationContactConsentUseCase {
  const UpdateSimulationContactConsentUseCase({required this._repository});

  final FinancingRepository _repository;

  Future<Result<bool>> call({
    required String simulationId,
    required bool consent,
  }) {
    final trimmed = simulationId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Simulation ID is required.')),
      );
    }
    return _repository.updateContactConsent(
      simulationId: trimmed,
      consent: consent,
    );
  }
}

/// Deletes a saved simulation and emits [SimulationDeletedEvent].
class DeleteSimulationUseCase {
  const DeleteSimulationUseCase({
    required this._repository,
    required this._eventBus,
  });

  final FinancingRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<void>> call(String simulationId) async {
    final trimmed = simulationId.trim();
    if (trimmed.isEmpty) {
      return const Err(
        ValidationFailure(message: 'Simulation ID is required.'),
      );
    }
    final result = await _repository.deleteSimulation(trimmed);
    if (result.isSuccess) {
      _eventBus.publish(SimulationDeletedEvent(simulationId: trimmed));
    }
    return result;
  }
}
