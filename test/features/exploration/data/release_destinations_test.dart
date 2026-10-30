import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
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
