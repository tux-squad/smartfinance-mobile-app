import '../../../../core/domain/result/result.dart';
import '../../../iam/domain/value_objects/iam_value_objects.dart';
import '../entities/customer_profile.dart';

/// Repository contract for buyer profiles and RENIEC DNI lookup.
abstract interface class ProfilesRepository {
  Future<Result<CustomerProfile>> createProfile(SaveProfileCommand command);

  Future<Result<CustomerProfile>> getProfileById(String profileId);

  Future<Result<CustomerProfile>> getProfileByUserId(String userId);

  Future<Result<CustomerProfile>> updateProfile({
    required String profileId,
    required SaveProfileCommand command,
  });

  Future<Result<void>> deleteProfile(String profileId);

  Future<Result<ReniecDniInfo>> lookupReniecDni(
    DniNumber dni, {
    String? onboardingToken,
  });
}
