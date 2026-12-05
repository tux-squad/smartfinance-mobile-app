import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/api_client.dart';
import '../dtos/profile_dtos.dart';

/// Remote REST datasource for the Profiles Bounded Context.
class ProfilesRemoteDataSource {
  const ProfilesRemoteDataSource({required this._apiClient});

  final ApiClient _apiClient;

  Future<Result<ProfileDto>> createProfile(SaveProfileRequestDto request) {
    return _apiClient.post(
      '/api/v1/profiles',
      body: request.toJson(),
      parser: (json) => ProfileDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<ProfileDto>> getProfileById(String profileId) {
    return _apiClient.get(
      '/api/v1/profiles/$profileId',
      parser: (json) => ProfileDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<ProfileDto>> getProfileByUserId(String userId) {
    return _apiClient.get(
      '/api/v1/profiles/users/$userId',
      parser: (json) => ProfileDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<ProfileDto>> updateProfile({
    required String profileId,
    required SaveProfileRequestDto request,
  }) {
    return _apiClient.put(
      '/api/v1/profiles/$profileId',
      body: request.toJson(),
      parser: (json) => ProfileDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<void>> deleteProfile(String profileId) {
    return _apiClient.delete('/api/v1/profiles/$profileId');
  }

  Future<Result<ReniecDniDto>> lookupReniecDni(
    String dni, {
    String? onboardingToken,
  }) {
    return _apiClient.get(
      '/api/v1/profiles/reniec/dni/$dni',
      bearerToken: onboardingToken,
      parser: (json) => ReniecDniDto.fromJson(json as Map<String, dynamic>),
    );
  }
}
