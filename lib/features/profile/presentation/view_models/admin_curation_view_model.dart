import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/profile/data/services/admin_curation_api_service.dart';
import 'package:viaja_app/features/profile/domain/models/admin_curation_models.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';

/// State manager for the Admin curation queue on mobile.
class AdminCurationViewModel extends Notifier<AdminCurationState> {
  AdminCurationApiService get _api => ref.read(adminCurationApiServiceProvider);

  @override
  AdminCurationState build() {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final prev = previous?.value;
      final curr = next.value;
      final changed =
          prev?.isLoggedIn != curr?.isLoggedIn ||
          prev?.userId != curr?.userId ||
          prev?.userRole != curr?.userRole ||
          prev?.accessToken != curr?.accessToken;
      if (!changed) return;
      if (curr != null && curr.isLoggedIn && curr.isAdmin) {
        Future.microtask(load);
      } else {
        state = const AdminCurationState();
      }
    });
    final session = ref.read(sessionProvider).value;
    if (session != null && session.isLoggedIn && session.isAdmin) {
      Future.microtask(load);
    }
    return const AdminCurationState();
  }

  static String messageOf(Object error) {
    if (error is ApiException) return error.message;
    return 'Terjadi gangguan saat memproses kurasi. Coba lagi.';
  }

  Future<void> load() async {
    final session = ref.read(sessionProvider).value;
    if (!canAccessAdminMenu(session: session)) {
      state = const AdminCurationState(errorMessage: adminForbiddenMessage);
      return;
    }
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait([
        _api.fetchPendingDestinationSubmissions(),
        _api.fetchPendingContributions(),
      ]);
      if (!ref.mounted) return;
      final submissions = results[0] as List<AdminDestinationSubmission>;
      final contributions =
          results[1]
              as ({
                List<AdminPendingEvent> events,
                List<AdminPendingMission> missions,
              });
      state = state.copyWith(
        isLoading: false,
        destinationSubmissions: submissions,
        pendingEvents: contributions.events,
        pendingMissions: contributions.missions,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, errorMessage: messageOf(error));
    }
  }

  Future<AdminDestinationSubmission?> fetchSubmissionById(int id) async {
    for (final existing in state.destinationSubmissions) {
      if (existing.id == id) return existing;
    }
    try {
      return await _api.fetchDestinationSubmission(id);
    } catch (_) {
      return null;
    }
  }

  Future<String?> _runAndRefresh(
    Future<void> Function() action, {
    bool refreshDestinations = false,
  }) async {
    try {
      await action();
      await load();
      ref.read(contributorViewModelProvider.notifier).load();
      if (refreshDestinations) {
        ref.read(destinationDirectoryProvider.notifier).refresh();
      }
      return null;
    } catch (error) {
      return messageOf(error);
    }
  }

  Future<String?> approveDestination(int id, {String? notes}) => _runAndRefresh(
    () => _api.approveDestinationSubmission(id, notes: notes),
    refreshDestinations: true,
  );

  Future<String?> rejectDestination(int id, {required String notes}) =>
      _runAndRefresh(() => _api.rejectDestinationSubmission(id, notes: notes));

  Future<String?> approveEvent(int id, {String? notes}) =>
      _runAndRefresh(() => _api.approveEvent(id, notes: notes));

  Future<String?> rejectEvent(int id, {required String notes}) =>
      _runAndRefresh(() => _api.rejectEvent(id, notes: notes));

  Future<String?> approveMission(int id, {String? notes, int? badgeId}) =>
      _runAndRefresh(
        () => _api.approveMission(id, notes: notes, badgeId: badgeId),
        refreshDestinations: true,
      );

  Future<String?> rejectMission(int id, {required String notes}) =>
      _runAndRefresh(() => _api.rejectMission(id, notes: notes));
}

final adminCurationViewModelProvider =
    NotifierProvider<AdminCurationViewModel, AdminCurationState>(
      AdminCurationViewModel.new,
    );
