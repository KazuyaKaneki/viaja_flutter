import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/profile/domain/models/remote_profile.dart';

class AccountRemoteRepository {
  final ApiClient _client;

  AccountRemoteRepository(this._client);

  Future<RemoteProfile> fetchProfile() async {
    final response = await _client.get(ApiConstants.meProfile);
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Respons profil tidak dikenali');
    }
    return RemoteProfile.fromJson(response);
  }

  Future<UserProgress> fetchProgress() async {
    final response = await _client.get(ApiConstants.gamificationProgress);
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons progres tidak dikenali');
    }
    return UserProgress.fromApi(data);
  }
}

final accountRemoteRepositoryProvider = Provider<AccountRemoteRepository>((
  ref,
) {
  return AccountRemoteRepository(ref.watch(apiClientProvider));
});
