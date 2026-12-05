import '../../../../core/domain/result/result.dart';
import '../../../iam/domain/value_objects/iam_value_objects.dart';
import '../../domain/entities/customer_profile.dart';
import '../../domain/repositories/profiles_repository.dart';

/// Looks up Peruvian RENIEC DNI metadata using an access JWT or onboardingToken.
class LookupReniecDniUseCase {
  const LookupReniecDniUseCase({required this._repository});

  final ProfilesRepository _repository;

  Future<Result<ReniecDniInfo>> call(
    String rawDni, {
    String? onboardingToken,
  }) {
    return switch (DniNumber.create(rawDni)) {
      Err<DniNumber>(:final failure) => Future.value(Err(failure)),
      Success<DniNumber>(:final value) => _repository.lookupReniecDni(
          value,
          onboardingToken: onboardingToken,
        ),
    };
  }
}
