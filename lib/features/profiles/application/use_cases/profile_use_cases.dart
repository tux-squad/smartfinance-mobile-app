import '../../../../core/domain/events/domain_event.dart';
import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';
import '../../../iam/domain/value_objects/iam_value_objects.dart';
import '../../domain/entities/customer_profile.dart';
import '../../domain/events/profile_domain_events.dart';
import '../../domain/repositories/profiles_repository.dart';
import '../../domain/value_objects/profile_value_objects.dart';

Result<SaveProfileCommand> _validateProfileCommand({
  String? userId,
  required String email,
  required String nationalId,
  required String fullLegalNames,
  required DateTime dateOfBirth,
  required String phoneCountryCode,
  required String mobilePhone,
  required double monthlyIncomeAmount,
  required String monthlyIncomeCurrency,
  required String employmentStatus,
}) {
  final trimmedNames = fullLegalNames.trim();
  if (trimmedNames.isEmpty || trimmedNames.length > 150) {
    return const Err(
      ValidationFailure(
        message: 'Full legal names must be between 1 and 150 characters.',
      ),
    );
  }
  if (!dateOfBirth.isBefore(DateTime.now())) {
    return const Err(
      ValidationFailure(message: 'Date of birth must be in the past.'),
    );
  }
  if (employmentStatus.trim().isEmpty) {
    return const Err(
      ValidationFailure(message: 'Employment status is required.'),
    );
  }

  final emailResult = EmailAddress.create(email);
  if (emailResult case Err<EmailAddress>(:final failure)) {
    return Err(failure);
  }
  final nationalIdResult = NationalId.create(nationalId);
  if (nationalIdResult case Err<NationalId>(:final failure)) {
    return Err(failure);
  }
  final phoneResult = PhoneContact.create(
    countryCode: phoneCountryCode,
    mobilePhone: mobilePhone,
  );
  if (phoneResult case Err<PhoneContact>(:final failure)) {
    return Err(failure);
  }
  final incomeResult = MonthlyIncome.create(
    amount: monthlyIncomeAmount,
    currency: monthlyIncomeCurrency,
  );
  if (incomeResult case Err<MonthlyIncome>(:final failure)) {
    return Err(failure);
  }

  return Success(
    SaveProfileCommand(
      userId: userId?.trim(),
      email: (emailResult as Success<EmailAddress>).value,
      nationalId: (nationalIdResult as Success<NationalId>).value,
      fullLegalNames: trimmedNames,
      dateOfBirth: dateOfBirth,
      phoneContact: (phoneResult as Success<PhoneContact>).value,
      monthlyIncome: (incomeResult as Success<MonthlyIncome>).value,
      employmentStatus: employmentStatus.trim(),
    ),
  );
}

/// Creates a customer profile and publishes [ProfileCreatedEvent].
class CreateProfileUseCase {
  const CreateProfileUseCase({
    required this._repository,
    required this._eventBus,
  });

  final ProfilesRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<CustomerProfile>> call({
    required String userId,
    required String email,
    required String nationalId,
    required String fullLegalNames,
    required DateTime dateOfBirth,
    required String phoneCountryCode,
    required String mobilePhone,
    required double monthlyIncomeAmount,
    required String monthlyIncomeCurrency,
    required String employmentStatus,
  }) async {
    if (userId.trim().isEmpty) {
      return const Err(ValidationFailure(message: 'User ID is required.'));
    }

    final commandResult = _validateProfileCommand(
      userId: userId,
      email: email,
      nationalId: nationalId,
      fullLegalNames: fullLegalNames,
      dateOfBirth: dateOfBirth,
      phoneCountryCode: phoneCountryCode,
      mobilePhone: mobilePhone,
      monthlyIncomeAmount: monthlyIncomeAmount,
      monthlyIncomeCurrency: monthlyIncomeCurrency,
      employmentStatus: employmentStatus,
    );

    if (commandResult case Err<SaveProfileCommand>(:final failure)) {
      return Err(failure);
    }

    final result = await _repository.createProfile(
      (commandResult as Success<SaveProfileCommand>).value,
    );

    if (result case Success<CustomerProfile>(value: final profile)) {
      _eventBus.publish(
        ProfileCreatedEvent(profileId: profile.id, userId: profile.userId),
      );
    }

    return result;
  }
}

/// Retrieves a customer profile by profile UUID.
class GetProfileByIdUseCase {
  const GetProfileByIdUseCase({required this._repository});

  final ProfilesRepository _repository;

  Future<Result<CustomerProfile>> call(String profileId) {
    final trimmed = profileId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'Profile ID is required.')),
      );
    }
    return _repository.getProfileById(trimmed);
  }
}

/// Retrieves a customer profile by IAM user ID.
class GetProfileByUserIdUseCase {
  const GetProfileByUserIdUseCase({required this._repository});

  final ProfilesRepository _repository;

  Future<Result<CustomerProfile>> call(String userId) {
    final trimmed = userId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Err(ValidationFailure(message: 'User ID is required.')),
      );
    }
    return _repository.getProfileByUserId(trimmed);
  }
}

/// Updates an existing buyer profile and publishes [ProfileUpdatedEvent].
class UpdateProfileUseCase {
  const UpdateProfileUseCase({
    required this._repository,
    required this._eventBus,
  });

  final ProfilesRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<CustomerProfile>> call({
    required String profileId,
    required String email,
    required String nationalId,
    required String fullLegalNames,
    required DateTime dateOfBirth,
    required String phoneCountryCode,
    required String mobilePhone,
    required double monthlyIncomeAmount,
    required String monthlyIncomeCurrency,
    required String employmentStatus,
  }) async {
    final trimmedId = profileId.trim();
    if (trimmedId.isEmpty) {
      return const Err(ValidationFailure(message: 'Profile ID is required.'));
    }

    final commandResult = _validateProfileCommand(
      email: email,
      nationalId: nationalId,
      fullLegalNames: fullLegalNames,
      dateOfBirth: dateOfBirth,
      phoneCountryCode: phoneCountryCode,
      mobilePhone: mobilePhone,
      monthlyIncomeAmount: monthlyIncomeAmount,
      monthlyIncomeCurrency: monthlyIncomeCurrency,
      employmentStatus: employmentStatus,
    );

    if (commandResult case Err<SaveProfileCommand>(:final failure)) {
      return Err(failure);
    }

    final result = await _repository.updateProfile(
      profileId: trimmedId,
      command: (commandResult as Success<SaveProfileCommand>).value,
    );

    if (result case Success<CustomerProfile>(value: final profile)) {
      _eventBus.publish(
        ProfileUpdatedEvent(
          profileId: profile.id,
          userId: profile.userId,
          monthlyIncomeAmount: profile.monthlyIncomeAmount,
          monthlyIncomeCurrency: profile.monthlyIncomeCurrency,
        ),
      );
    }

    return result;
  }
}

/// Deletes a buyer profile and publishes [ProfileDeletedEvent].
class DeleteProfileUseCase {
  const DeleteProfileUseCase({
    required this._repository,
    required this._eventBus,
  });

  final ProfilesRepository _repository;
  final DomainEventBus _eventBus;

  Future<Result<void>> call(String profileId) async {
    final trimmed = profileId.trim();
    if (trimmed.isEmpty) {
      return const Err(ValidationFailure(message: 'Profile ID is required.'));
    }

    final result = await _repository.deleteProfile(trimmed);
    if (result.isSuccess) {
      _eventBus.publish(ProfileDeletedEvent(profileId: trimmed));
    }
    return result;
  }
}
