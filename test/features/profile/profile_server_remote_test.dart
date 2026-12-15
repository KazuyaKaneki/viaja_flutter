import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/server_url.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/profile/data/repositories/account_remote_repository.dart';
import 'package:viaja_app/features/profile/data/repositories/badge_remote_repository.dart';
import 'package:viaja_app/features/profile/data/repositories/profile_repository.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/domain/models/remote_profile.dart';
import 'package:viaja_app/features/profile/presentation/view_models/account_sync_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/profile/presentation/views/gallery_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_edit_view.dart';

import '../../helpers/fake_auth_repository.dart';

const _base = 'http://fake.local';

Map<String, dynamic> _profile({
  String name = 'Rakha Putra',
  String username = 'rakha_putra',
  String? avatar = '/storage/avatars/a.jpg',
  String? cover = 'http://127.0.0.1:8000/storage/covers/c.jpg',
  int photos = 2,
  List<String> featured = const ['3'],
}) => {
  'id': '42',
  'name': name,
  'username': username,
  'bio': null,
  'email': 'user@viaja.com',
  'phone': null,
  'domicile': 'Jl. Dago Asri No. 12, Bandung, Jawa Barat',
  'avatar_path': avatar,
  'cover_path': cover,
  'level': 3,
  'xp': 3550,
  'level_title': 'Level 3 Wanderer',
  'rank_badge': 'Penjelajah Pemula',
  'destinations_count': 1,
  'followers_count': 2,
  'following_count': 0,
  'photos_count': photos,
  'featured_badge_ids': featured,
  'is_contributor': false,
};

Map<String, dynamic> _photo(String id, int likes) => {
  'id': id,
  'title': 'Foto $id',
  'location': 'Nusantara',
  'date': '23 Oct 2026',
  'likes_count': likes,
  'image_path': '/storage/posts/$id.jpg',
  'category_tag': 'Gunung & Alam',
  'caption': 'Caption $id',
  'is_liked_by_user': false,
};

Map<String, dynamic> _badge(String id, {bool unlocked = true}) => {
  'id': id,
  'name': 'Lencana $id',
  'subtitle': 'Budaya & Candi',
  'location': 'Destinasi Budaya & Candi',
  'description': '',
  'category': 'unesco',
  'xp_reward': 200,
  'difficulty': 'easy',
  'is_unlocked': unlocked,
  'is_featured': id == '3',
  'unlocked_at': unlocked ? '2026-10-22T03:00:00.000000Z' : null,
  'progress_current': unlocked ? 1 : 0,
  'progress_target': 1,
  'requirement': 'Check-in di 1 destinasi Budaya & Candi yang berbeda',
  'verification_method': 'Check-in GPS',
};

http.Response _json(Object data, [int status = 200]) =>
    http.Response(jsonEncode(data), status);

/// Fake server for the own-profile endpoints; records the requests.
class _Server {
  final List<http.Request> requests = [];
  Map<String, dynamic> profile = _profile();
  List<Map<String, dynamic>> photos = [_photo('11', 5), _photo('12', 7)];
  http.Response? profileUpdateError;
  http.Response? featuredError;
  http.Response? avatarDeleteError;

  late final client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    if (path == '/api/me/avatar' && request.method == 'DELETE') {
      if (avatarDeleteError != null) return avatarDeleteError!;
      profile = _profile(
        name: profile['name'] as String,
        username: profile['username'] as String,
        avatar: null,
        cover: profile['cover_path'] as String?,
        photos: profile['photos_count'] as int,
        featured: List<String>.from(profile['featured_badge_ids'] as List),
      );
      return _json({
        'data': profile,
        'message': 'Foto profil berhasil dihapus.',
      });
    }
    if (path == '/api/me/profile' && request.method == 'PUT') {
      if (profileUpdateError != null) return profileUpdateError!;
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      profile = _profile(name: body['name'], username: body['username']);
      return _json({'data': profile, 'message': 'ok'});
    }
    if (path == '/api/me/profile') {
      return _json({'data': profile, 'message': 'ok'});
    }
    if (path == '/api/me/photos') {
      return _json({'data': photos, 'message': 'ok'});
    }
    if (path.startsWith('/api/me/photos/') && request.method == 'DELETE') {
      final id = path.split('/').last;
      photos = photos.where((p) => p['id'] != id).toList();
      return _json({'data': null, 'message': 'ok'});
    }
    if (path == '/api/me/visited-destinations') {
      return _json({
        'data': [
          {
            'name': 'Candi Borobudur',
            'region': 'Magelang, Jawa Tengah',
            'date': '05 Dec 2026',
            'category': null,
            'image_path': '/storage/destinations/b.jpg',
          },
        ],
        'message': 'ok',
      });
    }
    if (path == '/api/me/badges/featured') {
      if (featuredError != null) return featuredError!;
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      profile = _profile(
        featured: [for (final id in body['badge_ids'] as List) '$id'],
      );
      return _json({'data': profile, 'message': 'ok'});
    }
    if (path == '/api/me/badges') {
      return _json({
        'data': [_badge('3'), _badge('5'), _badge('9', unlocked: false)],
        'message': 'ok',
      });
    }
    if (path == '/api/gamification/progress') {
      return _json({
        'data': {
          'total_xp': 3550,
          'level': 3,
          'xp_in_level': 1300,
          'xp_for_level': 1500,
          'weekly_xp': 0,
        },
        'message': 'ok',
      });
    }
    return _json({'data': [], 'message': 'ok'});
  });
}

ProviderContainer _container(_Server server) {
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      apiClientProvider.overrideWithValue(
        ApiClient(client: server.client, baseUrl: _base),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Signs in and runs the account sync (profile, photos, badges).
Future<void> _signInAndSync(ProviderContainer container) async {
  await container.read(sessionProvider.future);
  container.read(profileViewModelProvider);
  container.read(accountSyncProvider);
  await container
      .read(sessionProvider.notifier)
      .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
  await container.read(accountSyncProvider.notifier).refresh();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('server urls', () {
    test('storage paths and loopback hosts move to the base url', () {
      expect(
        resolveServerUrl('/storage/a.jpg', 'http://10.0.2.2:8000'),
        'http://10.0.2.2:8000/storage/a.jpg',
      );
      expect(
        resolveServerUrl(
          'http://127.0.0.1:8000/storage/a.jpg',
          'http://10.0.2.2:8000',
        ),
        'http://10.0.2.2:8000/storage/a.jpg',
      );
      expect(
        resolveServerUrl('https://cdn.example.com/a.jpg', _base),
        'https://cdn.example.com/a.jpg',
      );
      expect(
        resolveServerUrl('assets/images/a.png', _base),
        'assets/images/a.png',
      );
    });
  });

  group('RemoteProfile', () {
    test('parses avatar, cover, photo count and featured badges', () {
      final remote = RemoteProfile.fromJson({
        'data': _profile(avatar: null, featured: const ['3', '7']),
      });
      expect(remote.username, 'rakha_putra');
      expect(remote.avatarPath, isNull);
      expect(remote.coverPath, 'http://127.0.0.1:8000/storage/covers/c.jpg');
      expect(remote.photosCount, 2);
      expect(remote.featuredBadgeIds, ['3', '7']);
      expect(remote.bio, isNull);
    });

    test('the repository resolves image urls', () async {
      final server = _Server();
      final remote = await AccountRemoteRepository(
        ApiClient(client: server.client, baseUrl: _base),
      ).fetchProfile();
      expect(remote.avatarPath, '$_base/storage/avatars/a.jpg');
      expect(remote.coverPath, '$_base/storage/covers/c.jpg');
    });

    test('applying a server profile keeps the server values', () {
      final repo = ProfileRepository();
      expect(repo.getUserProfile().photosCount, 0);
      repo.applyRemoteProfile(
        RemoteProfile.fromJson({
          'data': _profile(avatar: '$_base/storage/avatars/a.jpg', photos: 3),
        }),
      );
      repo.applySessionIdentity(name: 'Rakha Putra', email: 'user@viaja.com');

      final profile = repo.getUserProfile();
      expect(profile.photosCount, 3);
      expect(profile.username, 'rakha_putra');
      expect(profile.avatarPath, '$_base/storage/avatars/a.jpg');
      expect(profile.bio, '');
      expect(profile.domicile, 'Jl. Dago Asri No. 12, Bandung, Jawa Barat');

      repo.clearServerData();
      expect(repo.getUserProfile().photosCount, 0);
    });
  });

  group('signed in', () {
    test('photo dates use Indonesian month names', () async {
      final container = _container(_Server());
      await _signInAndSync(container);

      final photos = container.read(profileViewModelProvider).photos;
      expect(photos.first.date, '23 Okt 2026');
    });

    test('sync fills the visited destinations', () async {
      final container = _container(_Server());
      await _signInAndSync(container);

      final item = container
          .read(profileViewModelProvider)
          .destinations
          .single;
      expect(item.name, 'Candi Borobudur');
      expect(item.date, '05 Des 2026');
      expect(item.category, 'Destinasi');
      expect(item.imagePath, '$_base/storage/destinations/b.jpg');
    });

    test('sync fills profile, gallery and featured badges', () async {
      final server = _Server();
      final container = _container(server);
      await _signInAndSync(container);

      final state = container.read(profileViewModelProvider);
      expect(state.userProfile.username, 'rakha_putra');
      expect(state.userProfile.avatarPath, '$_base/storage/avatars/a.jpg');
      expect(state.userProfile.photosCount, 2);
      expect(state.photos.map((p) => p.id), ['11', '12']);
      expect(state.photos.first.imagePath, '$_base/storage/posts/11.jpg');
      expect(state.selectedBadgeIds, ['server-badge-3']);
      expect(state.featuredBadges.single.id, 'server-badge-3');

      final selectable = container
          .read(profileViewModelProvider.notifier)
          .selectableFeaturedBadges();
      expect(selectable.every((b) => b.id.startsWith('server-badge-')), isTrue);
    });

    test('edit profile saves on the server and renames the session', () async {
      final server = _Server();
      final container = _container(server);
      await _signInAndSync(container);
      final viewModel = container.read(profileViewModelProvider.notifier);
      final current = container.read(profileViewModelProvider).userProfile;

      final ok = await viewModel.updateProfile(
        current.copyWith(
          name: 'Rakha Baru',
          username: 'rakha_baru',
          bio: 'Suka mendaki',
          phone: '0811',
          domicile: 'Semarang',
        ),
      );

      expect(ok, isTrue);
      final put = server.requests.lastWhere(
        (r) => r.method == 'PUT' && r.url.path == '/api/me/profile',
      );
      expect(jsonDecode(put.body), {
        'name': 'Rakha Baru',
        'username': 'rakha_baru',
        'bio': 'Suka mendaki',
        'phone': '0811',
        'domicile': 'Semarang',
      });
      // Unchanged server images are not uploaded again.
      expect(
        server.requests.where((r) => r.url.path == '/api/me/avatar'),
        isEmpty,
      );
      final profile = container.read(profileViewModelProvider).userProfile;
      expect(profile.name, 'Rakha Baru');
      expect(profile.username, 'rakha_baru');
      expect(container.read(sessionProvider).value?.userName, 'Rakha Baru');
    });

    test('edit profile shows the server validation error', () async {
      final server = _Server()
        ..profileUpdateError = _json({
          'status': 422,
          'error': 'The username has already been taken.',
        }, 422);
      final container = _container(server);
      await _signInAndSync(container);
      final viewModel = container.read(profileViewModelProvider.notifier);

      final ok = await viewModel.updateProfile(
        container
            .read(profileViewModelProvider)
            .userProfile
            .copyWith(username: 'ana'),
      );

      expect(ok, isFalse);
      expect(
        container.read(profileViewModelProvider).errorMessage,
        'The username has already been taken.',
      );
      expect(
        container.read(profileViewModelProvider).userProfile.username,
        'rakha_putra',
      );
    });

    test('featured badges are saved with server ids', () async {
      final server = _Server();
      final container = _container(server);
      await _signInAndSync(container);
      final viewModel = container.read(profileViewModelProvider.notifier);

      final ok = await viewModel.saveFeaturedBadges([
        'server-badge-5',
        'server-badge-3',
      ]);

      expect(ok, isTrue);
      final put = server.requests.lastWhere(
        (r) => r.url.path == '/api/me/badges/featured',
      );
      expect(jsonDecode(put.body), {
        'badge_ids': ['5', '3'],
      });
      expect(container.read(profileViewModelProvider).selectedBadgeIds, [
        'server-badge-5',
        'server-badge-3',
      ]);
    });

    test('a refused featured badge keeps the old selection', () async {
      final server = _Server()
        ..featuredError = _json({
          'status': 422,
          'error': 'Hanya lencana yang sudah terbuka yang bisa dipilih.',
        }, 422);
      final container = _container(server);
      await _signInAndSync(container);
      final viewModel = container.read(profileViewModelProvider.notifier);

      final ok = await viewModel.saveFeaturedBadges(['server-badge-9']);

      expect(ok, isFalse);
      expect(
        viewModel.errorMessage,
        'Hanya lencana yang sudah terbuka yang bisa dipilih.',
      );
      expect(container.read(profileViewModelProvider).selectedBadgeIds, [
        'server-badge-3',
      ]);
    });

    test('deleting a photo goes to the server and reloads', () async {
      final server = _Server();
      final container = _container(server);
      await _signInAndSync(container);

      final ok = await container
          .read(profileViewModelProvider.notifier)
          .deletePhoto('11');

      expect(ok, isTrue);
      expect(
        server.requests.any(
          (r) => r.method == 'DELETE' && r.url.path == '/api/me/photos/11',
        ),
        isTrue,
      );
      final state = container.read(profileViewModelProvider);
      expect(state.photos.map((p) => p.id), ['12']);
      expect(state.userProfile.photosCount, 1);
    });

    test(
      'signing out leaves the gallery empty when no server profile is active',
      () async {
        final server = _Server();
        final container = _container(server);
        await _signInAndSync(container);

        await container.read(sessionProvider.notifier).signOut();

        final state = container.read(profileViewModelProvider);
        expect(state.photos, isEmpty);
        expect(state.selectedBadgeIds, isEmpty);
      },
    );
  });

  group('offline', () {
    test('featured badges stay local without a server', () async {
      final container = _container(_Server());
      container.read(profileViewModelProvider);
      final viewModel = container.read(profileViewModelProvider.notifier);

      final ok = await viewModel.saveFeaturedBadges(['borobudur-master-kuil']);

      expect(ok, isTrue);
      expect(container.read(profileViewModelProvider).selectedBadgeIds, [
        'borobudur-master-kuil',
      ]);
      expect(container.read(serverBadgesProvider), isNull);
    });

    testWidgets('gallery stats use the real likes and followers', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      final repo = ProfileRepository()
        ..applyRemoteProfile(RemoteProfile.fromJson({'data': _profile()}));
      final likes = repo.getPhotos().fold<int>(0, (s, p) => s + p.likesCount);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [profileRepositoryProvider.overrideWithValue(repo)],
          child: const MaterialApp(home: GalleryView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('4.8k'), findsNothing);
      expect(find.text('0.0k'), findsNothing);
      expect(find.text(AppNumberFormatter.formatCompact(likes)), findsWidgets);
      // followers_count 2 from the server.
      expect(find.text('2'), findsWidgets);
    });

    testWidgets('edit profile takes a free-text domicile from the server', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      final repo = ProfileRepository()
        ..applyRemoteProfile(RemoteProfile.fromJson({'data': _profile()}));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [profileRepositoryProvider.overrideWithValue(repo)],
          child: const MaterialApp(home: ProfileEditView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final domicile = tester.widget<TextField>(
        find.byKey(const ValueKey('profile-edit-domicile')),
      );
      expect(
        domicile.controller?.text,
        'Jl. Dago Asri No. 12, Bandung, Jawa Barat',
      );
      final email = tester.widget<TextField>(
        find.widgetWithText(TextField, 'user@viaja.com'),
      );
      expect(email.readOnly, isTrue);
      expect(find.byType(Switch), findsNothing);
      expect(
        find.byKey(const ValueKey('profile-edit-contributor-status')),
        findsOneWidget,
      );
      expect(find.text('Penjelajah'), findsOneWidget);
    });

    test('AccountRemoteRepository.deleteAvatar sends DELETE /api/me/avatar', () async {
      final server = _Server();
      final repo = AccountRemoteRepository(
        ApiClient(client: server.client, baseUrl: _base),
      );

      final remote = await repo.deleteAvatar();

      expect(remote.avatarPath, isNull);
      expect(
        server.requests.any(
          (r) => r.method == 'DELETE' && r.url.path == '/api/me/avatar',
        ),
        isTrue,
      );
    });

    test('ProfileViewModel.deleteAvatar resets avatar when signed in', () async {
      final server = _Server();
      final container = _container(server);
      await _signInAndSync(container);

      expect(
        container.read(profileViewModelProvider).userProfile.avatarPath,
        '$_base/storage/avatars/a.jpg',
      );

      final ok = await container
          .read(profileViewModelProvider.notifier)
          .deleteAvatar();

      expect(ok, isTrue);
      expect(
        server.requests.any(
          (r) => r.method == 'DELETE' && r.url.path == '/api/me/avatar',
        ),
        isTrue,
      );
      expect(
        container.read(profileViewModelProvider).userProfile.avatarPath,
        UserProfile.neutralAvatarPath,
      );
    });

    test(
      'ProfileViewModel.deleteAvatar keeps old avatar and exposes error on failure',
      () async {
        final server = _Server()
          ..avatarDeleteError = _json({
            'status': 500,
            'error': 'Gagal menghapus foto profil di server.',
          }, 500);
        final container = _container(server);
        await _signInAndSync(container);

        final ok = await container
            .read(profileViewModelProvider.notifier)
            .deleteAvatar();

        expect(ok, isFalse);
        expect(
          container.read(profileViewModelProvider).errorMessage,
          'Gagal menghapus foto profil di server.',
        );
        expect(
          container.read(profileViewModelProvider).userProfile.avatarPath,
          '$_base/storage/avatars/a.jpg',
        );
      },
    );

    test('ProfileViewModel.deleteAvatar resets avatar when offline', () async {
      final repo = ProfileRepository()
        ..applyRemoteProfile(RemoteProfile.fromJson({'data': _profile()}));
      final container = ProviderContainer(
        overrides: [profileRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      expect(
        container.read(profileViewModelProvider).userProfile.avatarPath,
        '/storage/avatars/a.jpg',
      );

      final ok = await container
          .read(profileViewModelProvider.notifier)
          .deleteAvatar();

      expect(ok, isTrue);
      expect(
        container.read(profileViewModelProvider).userProfile.avatarPath,
        UserProfile.neutralAvatarPath,
      );
    });

    testWidgets(
      'ProfileEditView deletes custom avatar via confirmation modal bottom sheet',
      (tester) async {
        tester.view.physicalSize = const Size(400, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final server = _Server();
        final container = _container(server);
        await _signInAndSync(container);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: ProfileEditView()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('profile-explorer-avatar-edit')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('profile-edit-remove-avatar-option')),
          findsOneWidget,
        );
        expect(find.text('Hapus Foto Profil'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('profile-edit-remove-avatar-option')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('profile-edit-remove-avatar-confirm-sheet')),
          findsOneWidget,
        );
        expect(find.text('Hapus Foto Profil?'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('profile-edit-remove-avatar-confirm')),
        );
        await tester.pumpAndSettle();

        expect(
          server.requests.any(
            (r) => r.method == 'DELETE' && r.url.path == '/api/me/avatar',
          ),
          isTrue,
        );
        expect(
          container.read(profileViewModelProvider).userProfile.avatarPath,
          UserProfile.neutralAvatarPath,
        );
        expect(find.text('Foto profil berhasil dihapus.'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfileEditView hides Hapus Foto Profil when avatar is already neutral',
      (tester) async {
        tester.view.physicalSize = const Size(400, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final repo = ProfileRepository()
          ..applyRemoteProfile(
            RemoteProfile.fromJson({'data': _profile(avatar: null)}),
          );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [profileRepositoryProvider.overrideWithValue(repo)],
            child: const MaterialApp(home: ProfileEditView()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('profile-explorer-avatar-edit')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Ambil dari Kamera'), findsOneWidget);
        expect(find.text('Pilih dari Galeri'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('profile-edit-remove-avatar-option')),
          findsNothing,
        );
      },
    );
  });
}
