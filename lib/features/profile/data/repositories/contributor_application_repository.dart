import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/profile/data/services/contributor_application_api_service.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_application.dart';

class ContributorApplicationRepository {
  final ContributorApplicationApiService _api;

  const ContributorApplicationRepository(this._api);

  Future<ContributorApplication?> fetch() => _api.fetch();

  Future<ContributorApplication> submit(Map<String, dynamic> fields) =>
      _api.submit(fields);
}

final contributorApplicationRepositoryProvider =
    Provider<ContributorApplicationRepository>(
      (ref) => ContributorApplicationRepository(
        ref.watch(contributorApplicationApiServiceProvider),
      ),
    );
