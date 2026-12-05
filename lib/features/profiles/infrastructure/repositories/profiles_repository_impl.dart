import '../../../../core/domain/result/result.dart';
import '../../../iam/domain/value_objects/iam_value_objects.dart';
import '../../domain/entities/customer_profile.dart';
import '../../domain/repositories/profiles_repository.dart';
import '../datasources/profiles_remote_datasource.dart';
import '../dtos/profile_dtos.dart';

/// Concrete implementation of [ProfilesRepository].
class ProfilesRepositoryImpl implements ProfilesRepository {
  const ProfilesRepositoryImpl({required this._remoteDataSource});

  final ProfilesRemoteDataSource _remoteDataSource;

  @override
  Future<Result<CustomerProfile>> createProfile(
    SaveProfileCommand command,
  ) async {
    final result = await _remoteDataSource.createProfile(
      SaveProfileRequestDto(command, includeUserId: true),
    );
    return switch (result) {
      Success<ProfileDto>(:final value) => Success(value.toDomain()),
      Err<ProfileDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<CustomerProfile>> getProfileById(String profileId) async {
    final result = await _remoteDataSource.getProfileById(profileId);
    return switch (result) {
      Success<ProfileDto>(:final value) => Success(value.toDomain()),
      Err<ProfileDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<CustomerProfile>> getProfileByUserId(String userId) async {
    final result = await _remoteDataSource.getProfileByUserId(userId);
    return switch (result) {
      Success<ProfileDto>(:final value) => Success(value.toDomain()),
      Err<ProfileDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<CustomerProfile>> updateProfile({
    required String profileId,
    required SaveProfileCommand command,
  }) async {
    final result = await _remoteDataSource.updateProfile(
      profileId: profileId,
      request: SaveProfileRequestDto(command),
    );
    return switch (result) {
      Success<ProfileDto>(:final value) => Success(value.toDomain()),
      Err<ProfileDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<void>> deleteProfile(String profileId) {
    return _remoteDataSource.deleteProfile(profileId);
  }

  @override
  Future<Result<ReniecDniInfo>> lookupReniecDni(
    DniNumber dni, {
    String? onboardingToken,
  }) async {
    final result = await _remoteDataSource.lookupReniecDni(
      dni.value,
      onboardingToken: onboardingToken,
    );
    return switch (result) {
      Success<ReniecDniDto>(:final value) => Success(value.toDomain()),
      Err<ReniecDniDto>(:final failure) => Err(failure),
    };
  }
}
