import '../../../../core/domain/result/result.dart';
import '../../domain/entities/crm_entities.dart';
import '../../domain/repositories/crm_repository.dart';
import '../datasources/crm_remote_datasource.dart';
import '../dtos/crm_dtos.dart';

/// Concrete implementation of [CrmRepository].
class CrmRepositoryImpl implements CrmRepository {
  const CrmRepositoryImpl({required this._remoteDataSource});

  final CrmRemoteDataSource _remoteDataSource;

  @override
  Future<Result<Prospect>> createProspect(CreateProspectCommand command) async {
    final result = await _remoteDataSource.createProspect(
      CreateProspectRequestDto(command),
    );
    return switch (result) {
      Success<ProspectDto>(:final value) => Success(value.toDomain()),
      Err<ProspectDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<List<DateTime>>> getSuggestedTestDriveSlots({
    required String dealershipId,
    DateTime? date,
  }) {
    return _remoteDataSource.getSuggestedTestDriveSlots(
      dealershipId: dealershipId,
      date: date,
    );
  }

  @override
  Future<Result<TestDrive>> scheduleTestDrive(
    ScheduleTestDriveCommand command,
  ) async {
    final result = await _remoteDataSource.scheduleTestDrive(
      ScheduleTestDriveRequestDto(command),
    );
    return switch (result) {
      Success<TestDriveDto>(:final value) => Success(value.toDomain()),
      Err<TestDriveDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<List<TestDrive>>> getMyTestDrives() async {
    final result = await _remoteDataSource.getMyTestDrives();
    return switch (result) {
      Success<List<TestDriveDto>>(:final value) =>
        Success(value.map((dto) => dto.toDomain()).toList()),
      Err<List<TestDriveDto>>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<TestDrive>> getTestDriveById(String id) async {
    final result = await _remoteDataSource.getTestDriveById(id);
    return switch (result) {
      Success<TestDriveDto>(:final value) => Success(value.toDomain()),
      Err<TestDriveDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<TestDrive>> updateTestDriveStatus({
    required String id,
    required String status,
  }) async {
    final result = await _remoteDataSource.updateTestDriveStatus(
      id: id,
      status: status,
    );
    return switch (result) {
      Success<TestDriveDto>(:final value) => Success(value.toDomain()),
      Err<TestDriveDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<void>> cancelTestDrive(String id) =>
      _remoteDataSource.cancelTestDrive(id);
}
