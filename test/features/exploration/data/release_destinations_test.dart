import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/search/data/repositories/search_repository.dart';

const _pawonServer = RemoteDestination(
  id: 16,
  slug: 'candi-pawon',
  name: 'Candi Pawon',
  categoryName: 'Budaya & Candi',
  description: 'Deskripsi dari server.',
  latitude: -7.606128,
  longitude: 110.219560,
  checkInRadiusMeters: 100,
  xpReward: 200,
);

const _prambananServer = RemoteDestination(
  id: 3,
  name: 'Candi Prambanan',
  categoryName: 'Budaya & Candi',
  city: 'Sleman',
  latitude: -7.752,
  longitude: 110.4915,
);

class _FakeRepository extends DestinationRemoteRepository {
  final List<Map<String, dynamic>>? raw;

  _FakeRepository(this.raw) : super(ApiClient(baseUrl: 'http://fake.local'));

  @override
  Future<List<Map<String, dynamic>>> fetchAllRaw() async {
    final data = raw;
    if (data == null) throw Exception('offline');
    return data;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SampleData.enabled = false;
  });
  tearDown(SampleData.reset);

  final overlay = DestinationOverlay.build(const [
    _pawonServer,
    _prambananServer,
  ]);

  group('release build lists only what the server knows', () {
    test('catalog entries without a server match are hidden', () {
      final repository = ExplorationRepositoryImpl(overlay: overlay);
      final names = repository.getAllDestinations().map((d) => d.name);

      expect(names, containsAll(['Candi Pawon', 'Candi Prambanan']));
      expect(names.length, 2);
    });

    test('an empty server directory lists nothing', () {
      final repository = ExplorationRepositoryImpl();

      expect(repository.getAllDestinations(), isEmpty);
    });

    test('a matched entry uses the server description, not sample text', () {
      final repository = ExplorationRepositoryImpl(overlay: overlay);
      final pawon = repository.getAllDestinations().firstWhere(
        (d) => d.name == 'Candi Pawon',
      );

      expect(pawon.description, 'Deskripsi dari server.');
      expect(pawon.description, isNot(contains('DUMMY')));
      expect(pawon.weatherText, isEmpty);
    });

    test('no built-in description carries the DUMMY marker', () {
      SampleData.enabled = true;
      final repository = ExplorationRepositoryImpl();

      for (final destination in repository.getAllDestinations()) {
        expect(destination.description, isNot(contains('DUMMY')));
      }
    });

    test(
      'non-core DestinationCatalog slug destinations appear when SampleData is disabled',
      () {
        const lawangSewuServer = RemoteDestination(
          id: 25,
          slug: 'lawang-sewu',
          name: 'Lawang Sewu',
          categoryName: 'Budaya & Candi',
          city: 'Semarang',
          province: 'Jawa Tengah',
          latitude: -6.984722,
          longitude: 110.410833,
        );
        const ranuKumboloServer = RemoteDestination(
          id: 26,
          slug: 'ranu-kumbolo',
          name: 'Ranu Kumbolo',
          categoryName: 'Gunung & Alam',
          city: 'Lumajang',
          province: 'Jawa Timur',
          latitude: -8.027222,
          longitude: 112.923056,
        );
        final nonCoreOverlay = DestinationOverlay.build(const [
          lawangSewuServer,
          ranuKumboloServer,
        ]);

        final repository = ExplorationRepositoryImpl(overlay: nonCoreOverlay);
        final ids = repository.getAllDestinations().map((d) => d.id).toSet();

        expect(ids, containsAll(['lawang-sewu', 'ranu-kumbolo']));
        expect(
          repository.getDestinationById('lawang-sewu')?.assetPath,
          DestinationCatalog.lawangSewu.imagePath,
        );
      },
    );

    test(
      'byCatalogId entries without a local catalog entry still appear via _fromRemote',
      () {
        const customRemote = RemoteDestination(
          id: 999,
          slug: 'custom-unlisted',
          name: 'Destinasi Kustom',
          categoryName: 'Gunung & Alam',
          latitude: -7.1,
          longitude: 110.4,
        );
        const customOverlay = DestinationOverlay(
          byCatalogId: {'custom-unlisted': customRemote},
        );

        final repository = ExplorationRepositoryImpl(overlay: customOverlay);
        final names = repository.getAllDestinations().map((d) => d.name);

        expect(names, contains('Destinasi Kustom'));
      },
    );

    test('explorationRepositoryProvider includes non-core catalog destinations in release', () async {
      final raw = [
        {
          'id': 25,
          'slug': 'lawang-sewu',
          'name': 'Lawang Sewu',
          'latitude': -6.984722,
          'longitude': 110.410833,
          'city': 'Semarang',
        },
      ];
      final container = ProviderContainer(
        overrides: [
          destinationRemoteRepositoryProvider.overrideWithValue(
            _FakeRepository(raw),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(destinationDirectoryProvider.notifier).refresh();
      final destinations =
          container.read(explorationRepositoryProvider).getAllDestinations();

      expect(destinations.map((d) => d.id), contains('lawang-sewu'));
    });

    test('DestinationOverlay.build prefers slug match over normalized name fallback', () {
      const nameMatch = RemoteDestination(
        id: 101,
        name: 'Lawang Sewu',
        latitude: -6.98,
        longitude: 110.41,
      );
      const slugMatch = RemoteDestination(
        id: 102,
        slug: 'lawang-sewu',
        name: 'Museum Lawang Sewu Semarang',
        latitude: -6.9847,
        longitude: 110.4108,
      );

      final built = DestinationOverlay.build(const [nameMatch, slugMatch]);

      expect(built.forCatalogId('lawang-sewu')?.id, 102);
      expect(built.extras.map((e) => e.id), contains(101));
    });
  });

  test('a server-only destination can be found by id', () {
    final repository = SearchRepository(overlay: overlay);
    final id = _prambananServer.catalogStyleId;

    expect(repository.findDestination(id)?.name, 'Candi Prambanan');
  });

  test('a catalog id the server lacks is not found in release', () {
    final repository = SearchRepository(overlay: overlay);

    expect(repository.findDestination('lawang-sewu'), isNull);
  });

  group('offline cache', () {
    test('a successful refresh is restored when the server is down', () async {
      final raw = [
        {
          'id': 3,
          'name': 'Candi Prambanan',
          'latitude': -7.752,
          'longitude': 110.4915,
          'city': 'Sleman',
        },
      ];
      final online = ProviderContainer(
        overrides: [
          destinationRemoteRepositoryProvider.overrideWithValue(
            _FakeRepository(raw),
          ),
        ],
      );
      addTearDown(online.dispose);
      expect(
        await online.read(destinationDirectoryProvider.notifier).refresh(),
        isTrue,
      );

      final offline = ProviderContainer(
        overrides: [
          destinationRemoteRepositoryProvider.overrideWithValue(
            _FakeRepository(null),
          ),
        ],
      );
      addTearDown(offline.dispose);
      final notifier = offline.read(destinationDirectoryProvider.notifier);

      expect(await notifier.refresh(), isFalse);
      expect(
        offline.read(destinationDirectoryProvider).extras.map((d) => d.name),
        ['Candi Prambanan'],
      );
    });
  });
}
