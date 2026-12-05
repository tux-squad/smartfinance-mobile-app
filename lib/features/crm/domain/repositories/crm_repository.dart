import '../../../../core/domain/result/result.dart';
import '../entities/crm_entities.dart';

/// Repository contract for buyer prospect inquiries and test drive bookings.
abstract interface class CrmRepository {
  Future<Result<Prospect>> createProspect(CreateProspectCommand command);

  Future<Result<List<DateTime>>> getSuggestedTestDriveSlots({
    required String dealershipId,
    DateTime? date,
  });

  Future<Result<TestDrive>> scheduleTestDrive(ScheduleTestDriveCommand command);

  Future<Result<List<TestDrive>>> getMyTestDrives();

  Future<Result<TestDrive>> getTestDriveById(String id);

  Future<Result<TestDrive>> updateTestDriveStatus({
    required String id,
    required String status,
  });

  Future<Result<void>> cancelTestDrive(String id);
}
