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
    ref.read(destinationDirectoryProvider.notifier).refresh();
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
  }
}

final accountSyncProvider =
    NotifierProvider<AccountSyncNotifier, AccountSyncStatus>(
      AccountSyncNotifier.new,
    );
