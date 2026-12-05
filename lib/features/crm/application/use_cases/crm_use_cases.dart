import '../../../../core/domain/events/domain_event.dart';
import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../../iam/domain/value_objects/iam_value_objects.dart';
import '../../domain/entities/crm_entities.dart';
import '../../domain/events/crm_domain_events.dart';
import '../../domain/repositories/crm_repository.dart';

/// Submits a buyer prospect inquiry to a dealership.
class CreateProspectUseCase {
  const CreateProspectUseCase({
    required this._repository,
    required this._eventBus,
  });

  final CrmRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<Prospect>> call(CreateProspectCommand command) async {
    if (command.fullName.trim().isEmpty ||
        command.phone.trim().isEmpty ||
        command.interestedVehicleId.trim().isEmpty) {
      return const Err(
        ValidationFailure(
          message: 'Full name, phone, and interested vehicle ID are required.',
        ),
      );
    }
    if (EmailAddress.create(command.email)
        case Err<EmailAddress>(:final failure)) {
      return Err(failure);
    }

    final result = await _repository.createProspect(command);
    if (result case Success<Prospect>(value: final prospect)) {
      _eventBus.publish(
        ProspectSubmittedEvent(
          prospectId: prospect.id,
          interestedVehicleId: prospect.interestedVehicleId,
        ),
      );
    }
    return result;
  }
}

/// Fetches available 1-hour test drive slots for a dealership.
class GetSuggestedTestDriveSlotsUseCase {
  const GetSuggestedTestDriveSlotsUseCase({required this._repository});

  final CrmRepository _repository;

  Future<Result<List<DateTime>>> call({
    required String dealershipId,
    DateTime? date,
  }) {
    final trimmed = dealershipId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Dealership ID is required.')),
      );
    }
    return _repository.getSuggestedTestDriveSlots(
      dealershipId: trimmed,
      date: date,
    );
  }
}

/// Schedules a buyer test drive and publishes [TestDriveScheduledEvent].
class ScheduleTestDriveUseCase {
  const ScheduleTestDriveUseCase({
    required this._repository,
    required this._eventBus,
  });

  final CrmRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<TestDrive>> call(ScheduleTestDriveCommand command) async {
    if (command.vehicleId.trim().isEmpty ||
        command.dealershipId.trim().isEmpty) {
      return const Err(
        ValidationFailure(
          message: 'Vehicle ID and Dealership ID are required.',
        ),
      );
    }

    final result = await _repository.scheduleTestDrive(command);
    if (result case Success<TestDrive>(value: final booking)) {
      _eventBus.publish(
        TestDriveScheduledEvent(
          testDriveId: booking.id,
          vehicleId: booking.vehicleId,
          dealershipId: booking.dealershipId,
          scheduledDateTime: booking.scheduledDateTime,
        ),
      );
    }
    return result;
  }
}

/// Lists all test drive bookings for the authenticated buyer.
class GetMyTestDrivesUseCase {
  const GetMyTestDrivesUseCase({required this._repository});

  final CrmRepository _repository;

  Future<Result<List<TestDrive>>> call() => _repository.getMyTestDrives();
}

/// Updates the status of a buyer test drive booking.
class UpdateTestDriveStatusUseCase {
  const UpdateTestDriveStatusUseCase({required this._repository});

  final CrmRepository _repository;

  Future<Result<TestDrive>> call({
    required String id,
    required String status,
  }) {
    if (id.trim().isEmpty || status.trim().isEmpty) {
      return Future.value(
        const Err(
          ValidationFailure(message: 'Test drive ID and status are required.'),
        ),
      );
    }
    return _repository.updateTestDriveStatus(
      id: id.trim(),
      status: status.trim(),
    );
  }
}

/// Cancels a buyer test drive booking and publishes [TestDriveCancelledEvent].
class CancelTestDriveUseCase {
  const CancelTestDriveUseCase({
    required this._repository,
    required this._eventBus,
  });

  final CrmRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<void>> call(String id) async {
    final trimmed = id.trim();
    if (trimmed.isEmpty) {
      return const Err(
        ValidationFailure(message: 'Test drive ID is required.'),
      );
    }
    final result = await _repository.cancelTestDrive(trimmed);
    if (result.isSuccess) {
      _eventBus.publish(TestDriveCancelledEvent(testDriveId: trimmed));
    }
    return result;
  }
}
