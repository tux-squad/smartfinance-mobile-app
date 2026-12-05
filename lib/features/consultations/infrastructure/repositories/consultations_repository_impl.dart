import '../../../../core/domain/result/result.dart';
import '../../../catalog/domain/entities/vehicle.dart';
import '../../../catalog/infrastructure/dtos/vehicle_dto.dart';
import '../../domain/entities/ai_consultation.dart';
import '../../domain/repositories/consultations_repository.dart';
import '../datasources/consultations_remote_datasource.dart';
import '../dtos/consultation_dtos.dart';

/// Concrete implementation of [ConsultationsRepository].
class ConsultationsRepositoryImpl implements ConsultationsRepository {
  const ConsultationsRepositoryImpl({required this._remoteDataSource});

  final ConsultationsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<AiConsultation>> askConsultation(
    AskAiConsultationCommand command,
  ) async {
    final result = await _remoteDataSource.askConsultation(
      AskAiConsultationRequestDto(command),
    );
    return switch (result) {
      Success<AiConsultationDto>(:final value) => Success(value.toDomain()),
      Err<AiConsultationDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<List<AiConsultation>>> getHistory() async {
    final result = await _remoteDataSource.getHistory();
    return switch (result) {
      Success<List<AiConsultationDto>>(:final value) =>
        Success(value.map((dto) => dto.toDomain()).toList()),
      Err<List<AiConsultationDto>>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<List<Vehicle>>> getRecommendedVehicles() async {
    final result = await _remoteDataSource.getRecommendedVehicles();
    return switch (result) {
      Success<List<VehicleDto>>(:final value) =>
        Success(value.map((dto) => dto.toDomain()).toList()),
      Err<List<VehicleDto>>(:final failure) => Err(failure),
    };
  }
}
