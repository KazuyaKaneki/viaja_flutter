import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_application.dart';

class ContributorApplicationApiService {
  final ApiClient _client;

  const ContributorApplicationApiService(this._client);

  ContributorApplication? _application(dynamic response) {
    if (response is! Map<String, dynamic> || !response.containsKey('data')) {
      throw const FormatException(
        'Respons permintaan kontributor tidak dikenali.',
      );
    }
    final data = response['data'];
    if (data == null) return null;
    if (data is! Map<String, dynamic>) {
      throw const FormatException(
        'Data permintaan kontributor tidak dikenali.',
      );
    }
    return ContributorApplication.fromJson(data);
  }

  Future<ContributorApplication?> fetch() async =>
      _application(await _client.get(ApiConstants.contributorApplication));

  Future<ContributorApplication> submit(Map<String, dynamic> fields) async {
    final application = _application(
      await _client.post(ApiConstants.contributorApplication, body: fields),
    );
    if (application == null) {
      throw const FormatException(
        'Server tidak mengembalikan permintaan yang dikirim.',
      );
    }
    return application;
  }
}

final contributorApplicationApiServiceProvider =
    Provider<ContributorApplicationApiService>(
      (ref) => ContributorApplicationApiService(ref.watch(apiClientProvider)),
    );
