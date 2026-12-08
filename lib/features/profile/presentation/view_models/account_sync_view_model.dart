import 'package:viaja_app/features/profile/data/repositories/badge_remote_repository.dart';

import 'dart:math' as math;

import 'package:viaja_app/features/league/data/repositories/league_remote_repository.dart';
import 'package:viaja_app/features/home/data/repositories/notification_remote_repository.dart';
import 'package:viaja_app/features/journey/data/repositories/journey_remote_repository.dart';
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_remote_repository.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_remote_repository.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/data/repositories/check_in_repository.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/profile/data/repositories/account_remote_repository.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

enum AccountSyncStatus { idle, syncing, synced, offline }

class AccountSyncNotifier extends Notifier<AccountSyncStatus> {
  String? _syncedToken;

  @override
  AccountSyncStatus build() {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      _maybeSync(next.value);
    });
    Future.microtask(() => _maybeSync(ref.read(sessionProvider).value));
    return AccountSyncStatus.idle;
  }

  void _maybeSync(UserSession? session) {
    if (session == null || !session.isLoggedIn || !session.hasAccessToken) {
      _syncedToken = null;
      return;
    }
    if (_syncedToken == session.accessToken) return;
    _syncedToken = session.accessToken;
    refresh();
  }

  Future<void> refresh() async {
    state = AccountSyncStatus.syncing;
    final repository = ref.read(accountRemoteRepositoryProvider);
    final directory = ref.read(destinationDirectoryProvider.notifier).refresh();
    try {
      final (profile, progress) = await (
        repository.fetchProfile(),
        repository.fetchProgress(),
      ).wait;
      ref.read(profileViewModelProvider.notifier).applyRemoteProfile(profile);
      ref.read(userProgressProvider.notifier).applyServerProgress(progress);
      state = AccountSyncStatus.synced;
    } catch (_) {
      state = AccountSyncStatus.offline;
    }
    // Server ids map to local ids through the overlay, so wait for it.
    await directory;
    if (!ref.mounted) return;
    await (
      _restoreTodayCheckIns(),
      ref.read(serverStreakProvider.notifier).refresh(),
      ref.read(serverJourneyProvider.notifier).refresh(),
    ).wait;
    if (!ref.mounted) return;
    await (
      ref.read(serverLeagueProvider.notifier).refresh(),
      ref.read(serverBadgesProvider.notifier).refresh(),
      ref.read(serverMissionHistoryProvider.notifier).refresh(),
    ).wait;
    if (!ref.mounted) return;
    await (
      ref.read(explorationFavoritesProvider.notifier).restoreFromServer(),
      ref.read(serverNotificationsProvider.notifier).refresh(),
      ref.read(profileViewModelProvider.notifier).refreshServerPhotos(),
      ref.read(profileViewModelProvider.notifier).refreshServerDestinations(),
    ).wait;
  }

  /// Re-reads progress, streak, journey, league and mission history after an
  /// action whose XP
  /// the server decides (post, story, ...). Returns the XP gained since the
  /// last known total, or 0 when offline.
  Future<int> refreshXpStats() async {
    final before = ref.read(userProgressProvider).totalXp;
    try {
      final progress = await ref
          .read(accountRemoteRepositoryProvider)
          .fetchProgress();
      if (!ref.mounted) return 0;
      ref.read(userProgressProvider.notifier).applyServerProgress(progress);
      ref.read(serverStreakProvider.notifier).refresh();
      ref.read(serverJourneyProvider.notifier).refresh();
      ref.read(serverLeagueProvider.notifier).refresh();
      ref.read(serverBadgesProvider.notifier).refresh();
      ref.read(serverMissionHistoryProvider.notifier).refresh();
      ref.read(serverNotificationsProvider.notifier).refresh();
      ref.read(profileViewModelProvider.notifier).refreshServerDestinations();
      return math.max(0, progress.totalXp - before);
    } catch (_) {
      return 0;
    }
  }

  Future<void> _restoreTodayCheckIns() async {
    try {
      final entries = await ref.read(checkInRepositoryProvider).fetchToday();
      if (!ref.mounted) return;
      ref
          .read(checkedInDestinationsProvider.notifier)
          .restoreFromServer(entries, ref.read(destinationDirectoryProvider));
    } catch (_) {
      // Offline: keep whatever was recorded in this session.
    }
  }
}

final accountSyncProvider =
    NotifierProvider<AccountSyncNotifier, AccountSyncStatus>(
      AccountSyncNotifier.new,
    );
