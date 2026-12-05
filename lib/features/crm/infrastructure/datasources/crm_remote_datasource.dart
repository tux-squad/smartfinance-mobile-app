import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/api_client.dart';
import '../dtos/crm_dtos.dart';

/// Remote REST datasource for buyer CRM prospects and test drives.
class CrmRemoteDataSource {
  const CrmRemoteDataSource({required this._apiClient});

  final ApiClient _apiClient;

  Future<Result<ProspectDto>> createProspect(CreateProspectRequestDto request) {
    return _apiClient.post(
      '/api/v1/prospects',
      body: request.toJson(),
      parser: (json) => ProspectDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<List<DateTime>>> getSuggestedTestDriveSlots({
    required String dealershipId,
    DateTime? date,
  }) {
    final formattedDate = date != null
        ? '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}'
        : null;

    return _apiClient.get(
      '/api/v1/test-drives/suggested-slots',
      queryParameters: {
        'dealershipId': dealershipId,
        'date': ?formattedDate,
      },
      parser: (json) => (json as List<dynamic>)
          .whereType<String>()
          .map(DateTime.parse)
          .toList(),
    );
  }

  Future<Result<TestDriveDto>> scheduleTestDrive(
    ScheduleTestDriveRequestDto request,
  ) {
    return _apiClient.post(
      '/api/v1/test-drives',
      body: request.toJson(),
      parser: (json) => TestDriveDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<List<TestDriveDto>>> getMyTestDrives() {
    return _apiClient.get(
      '/api/v1/test-drives/me',
      parser: (json) => (json as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(TestDriveDto.fromJson)
          .toList(),
    );
  }

  Future<Result<TestDriveDto>> getTestDriveById(String id) {
    return _apiClient.get(
      '/api/v1/test-drives/$id',
      parser: (json) => TestDriveDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<TestDriveDto>> updateTestDriveStatus({
    required String id,
    required String status,
  }) {
    return _apiClient.patch(
      '/api/v1/test-drives/$id/status',
      body: {'status': status},
      parser: (json) => TestDriveDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<void>> cancelTestDrive(String id) {
    return _apiClient.delete('/api/v1/test-drives/$id');
  }
}
