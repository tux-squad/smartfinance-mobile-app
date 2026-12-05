import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../../catalog/domain/entities/vehicle.dart';
import '../../domain/entities/ai_consultation.dart';
import '../../domain/repositories/consultations_repository.dart';

/// Submits a financial advice prompt to the AI advisor.
class AskAiConsultationUseCase {
  const AskAiConsultationUseCase({required this._repository});

  final ConsultationsRepository _repository;

  Future<Result<AiConsultation>> call(AskAiConsultationCommand command) {
    if (command.prompt.trim().isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Consultation prompt is required.')),
      );
    }
    if (command.monthlyIncome != null && command.monthlyIncome! < 0) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Monthly income cannot be negative.'),
        ),
      );
    }
    if (command.maxBudget != null && command.maxBudget! <= 0) {
      return Future.value(
        const Err(ValidationFailure(message: 'Max budget must be positive.')),
      );
    }
    if (command.currency != null && command.currency!.trim().length != 3) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Currency must be a 3-letter ISO code.'),
        ),
      );
    }

    return _repository.askConsultation(command);
  }
}

/// Fetches the buyer's past AI financial consultations.
class GetConsultationHistoryUseCase {
  const GetConsultationHistoryUseCase({required this._repository});

  final ConsultationsRepository _repository;

  Future<Result<List<AiConsultation>>> call() => _repository.getHistory();
}

/// Fetches vehicles recommended by the AI advisor for the buyer.
class GetRecommendedVehiclesUseCase {
  const GetRecommendedVehiclesUseCase({required this._repository});

  final ConsultationsRepository _repository;

  Future<Result<List<Vehicle>>> call() => _repository.getRecommendedVehicles();
}
