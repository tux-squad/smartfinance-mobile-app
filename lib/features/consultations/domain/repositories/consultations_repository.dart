import '../../../../core/domain/result/result.dart';
import '../../../catalog/domain/entities/vehicle.dart';
import '../entities/ai_consultation.dart';

/// Repository contract for AI financial consultations and recommendations.
abstract interface class ConsultationsRepository {
  Future<Result<AiConsultation>> askConsultation(
    AskAiConsultationCommand command,
  );

  Future<Result<List<AiConsultation>>> getHistory();

  Future<Result<List<Vehicle>>> getRecommendedVehicles();
}
