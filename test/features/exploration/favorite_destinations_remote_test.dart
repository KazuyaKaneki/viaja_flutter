import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/providers/favorite_destinations_provider.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

const _borobudur = DestinationCatalog.candiBorobudurId;
const _ijen = DestinationCatalog.kawahIjenId;

class _Directory extends DestinationDirectoryNotifier {
  @override
  DestinationOverlay build() => const DestinationOverlay(
    byCatalogId: {
      _borobudur: RemoteDestination(id: 5, name: 'Candi Borobudur'),
    },
    extras: [
      RemoteDestination(
        id: 40,
        name: 'Curug Server',
        latitude: -7.2,
        longitude: 110.1,
      ),
    ],
  );
}

Future<ProviderContainer> _container(
  MockClientHandler handler, {
  bool signIn = true,
}) async {
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      apiClientProvider.overrideWithValue(
        ApiClient(baseUrl: 'http://api.test', client: MockClient(handler)),
      ),
      destinationDirectoryProvider.overrideWith(_Directory.new),
    ],
  );
  addTearDown(container.dispose);
  await container.read(sessionProvider.future);
  if (signIn) {
    await container
        .read(sessionProvider.notifier)
        .signIn(FakeAuthRepository.resultFor('rani@viaja.id'));
  }
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a toggle is saved to the server for known destinations', () async {
    final calls = <String>[];
    final container = await _container((request) async {
      calls.add('${request.method} ${request.url.path}');
      return http.Response(jsonEncode({'data': {}}), 200);
    });
    final favorites = container.read(explorationFavoritesProvider.notifier);

    favorites.toggle(_borobudur);
    favorites.toggle(_ijen); // not on the server: stays on the phone
    await Future<void>.delayed(Duration.zero);
    favorites.toggle(_borobudur);
    await Future<void>.delayed(Duration.zero);

    expect(calls, [
      'POST /api/destinations/5/favorite',
      'DELETE /api/destinations/5/favorite',
    ]);
    expect(container.read(explorationFavoritesProvider), {_ijen});
  });

  test('a server error flips the toggle back', () async {
    final container = await _container(
      (_) async =>
          http.Response(jsonEncode({'status': 404, 'error': 'Not found'}), 404),
    );

    container.read(explorationFavoritesProvider.notifier).toggle(_borobudur);
    expect(container.read(explorationFavoritesProvider), {_borobudur});
    await Future<void>.delayed(Duration.zero);

    expect(container.read(explorationFavoritesProvider), isEmpty);
  });

  test('signed out toggles stay local and make no request', () async {
    var calls = 0;
    final container = await _container((_) async {
      calls++;
      return http.Response('{}', 200);
    }, signIn: false);

    container.read(explorationFavoritesProvider.notifier).toggle(_borobudur);
    await Future<void>.delayed(Duration.zero);

    expect(calls, 0);
    expect(container.read(explorationFavoritesProvider), {_borobudur});
  });

  test('restore maps server ids and keeps local-only favorites', () async {
    final container = await _container((request) async {
      expect(request.url.path, '/api/me/favorite-destinations');
      return http.Response(
        jsonEncode({
          'current_page': 1,
          'last_page': 1,
          'data': [
            {'id': 5, 'name': 'Candi Borobudur'},
            {'id': 40, 'name': 'Curug Server'},
            {'id': 77, 'name': 'Belum dimuat'},
          ],
        }),
        200,
      );
    }, signIn: false);
    final favorites = container.read(explorationFavoritesProvider.notifier);
    favorites.toggle(_ijen);

    expect(await favorites.restoreFromServer(), isTrue);

    expect(container.read(explorationFavoritesProvider), {
      _ijen,
      _borobudur,
      'srv-40',
      'srv-77',
    });
  });

  test('Cari shares the same favorites', () async {
    final container = await _container(
      (_) async => http.Response(jsonEncode({'data': {}}), 200),
    );

    container.read(searchViewModelProvider.notifier).toggleFavorite(_ijen);

    expect(container.read(explorationFavoritesProvider), {_ijen});
    expect(container.read(searchViewModelProvider).favorites, {_ijen});
  });
}
