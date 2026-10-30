import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/repositories/favorite_destination_remote_repository.dart';

/// Favorite destination ids (local ids) shared by Home, Eksplorasi and
/// Cari. A toggle shows at once and is saved to the server when signed in;
/// the server undoing it (an error reply) flips it back, while an offline
/// toggle stays on the phone. Destinations the server does not know stay
/// local only.
class ExplorationFavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasSignedIn = previous?.value?.isLoggedIn ?? false;
      final isSignedIn = next.value?.isLoggedIn ?? false;
      if (wasSignedIn && !isSignedIn) state = const {};
    });
    return const {};
  }

  void toggle(String id) {
    final favorite = !state.contains(id);
    _set(id, favorite);
    _save(id, favorite);
  }

  bool isFavorite(String id) => state.contains(id);

  void clear() => state = const {};

  /// Replaces the favorites the server knows with the server's list; keeps
  /// local-only ones.
  Future<bool> restoreFromServer() async {
    try {
      final serverIds = await ref
          .read(favoriteDestinationRemoteRepositoryProvider)
          .fetchServerIds();
      if (!ref.mounted) return false;
      final overlay = ref.read(destinationDirectoryProvider);
      state = Set.unmodifiable({
        ...state.where((id) => overlay.serverIdForLocalId(id) == null),
        for (final serverId in serverIds)
          overlay.localIdForServerId(serverId) ?? 'srv-$serverId',
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  void _set(String id, bool favorite) {
    final updated = Set<String>.from(state);
    favorite ? updated.add(id) : updated.remove(id);
    state = Set.unmodifiable(updated);
  }

  Future<void> _save(String id, bool favorite) async {
    final session = ref.read(sessionProvider).value;
    if (session == null || !session.isLoggedIn || !session.hasAccessToken) {
      return;
    }
    final serverId = ref
        .read(destinationDirectoryProvider)
        .serverIdForLocalId(id);
    if (serverId == null) return;
    try {
      await ref
          .read(favoriteDestinationRemoteRepositoryProvider)
          .setFavorite(serverId, favorite);
    } on ApiException {
      if (ref.mounted && state.contains(id) == favorite) _set(id, !favorite);
    } catch (_) {
      // Offline: keep it on the phone.
    }
  }
}

final explorationFavoritesProvider =
    NotifierProvider<ExplorationFavoritesNotifier, Set<String>>(
      ExplorationFavoritesNotifier.new,
    );
