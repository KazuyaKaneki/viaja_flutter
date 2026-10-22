import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/search/data/repositories/search_repository.dart';

const _pawonServer = RemoteDestination(
  id: 16,
  name: 'Candi Pawon',
  categoryName: 'Budaya & Candi',
  latitude: -7.606128,
  longitude: 110.219560,
  checkInRadiusMeters: 100,
  xpReward: 200,
);

const _pinkServer = RemoteDestination(
  id: 29,
  name: 'Pantai Pink',
  categoryName: 'Bahari & Kepulauan',
  latitude: -8.601370,
  longitude: 119.520521,
  checkInRadiusMeters: 200,
  xpReward: 300,
);

const _prambananServer = RemoteDestination(
  id: 3,
  name: 'Candi Prambanan',
  categoryName: 'Budaya & Candi',
  city: 'Sleman',
  latitude: -7.752,
  longitude: 110.4915,
);

class _FakeDestinationRepository extends DestinationRemoteRepository {
  final List<RemoteDestination>? result;

  _FakeDestinationRepository(this.result)
    : super(ApiClient(baseUrl: 'http://fake.local'));

  @override
  Future<List<RemoteDestination>> fetchAll() async {
    final data = result;
    if (data == null) {
      throw const ApiException(statusCode: 500, message: 'down');
    }
    return data;
  }
}

void main() {
  group('RemoteDestination.fromJson', () {
    test('accepts numbers and numeric strings, keeps null coordinates', () {
      final fromNumbers = RemoteDestination.fromJson({
        'id': 16,
        'name': 'Candi Pawon',
        'category': {'name': 'Budaya & Candi'},
        'latitude': -7.606128,
        'longitude': 110.21956,
        'checkin_radius_m': 100,
        'xp_reward': 200,
      });
      expect(fromNumbers.latitude, -7.606128);
      expect(fromNumbers.categoryName, 'Budaya & Candi');
      expect(fromNumbers.hasCoordinates, isTrue);

      final fromStrings = RemoteDestination.fromJson({
        'id': '7',
        'name': 'Lama',
        'latitude': '-7.60787400',
        'longitude': '110.20375100',
      });
      expect(fromStrings.id, 7);
      expect(fromStrings.latitude, closeTo(-7.607874, 1e-9));

      final missing = RemoteDestination.fromJson({'id': 8, 'name': 'Kosong'});
      expect(missing.latitude, isNull);
      expect(missing.hasCoordinates, isFalse);
    });
  });

  group('DestinationOverlay.build', () {
    test('matches catalog entries by exact and prefix names', () {
      final overlay = DestinationOverlay.build([
        _pawonServer,
        _pinkServer,
        _prambananServer,
      ]);

      expect(overlay.serverIdFor(DestinationCatalog.candiPawonId), 16);
      expect(overlay.serverIdFor(DestinationCatalog.pantaiPinkId), 29);
      expect(overlay.extras.map((d) => d.name), ['Candi Prambanan']);
    });

    test('ignores server rows without coordinates', () {
      final overlay = DestinationOverlay.build([
        const RemoteDestination(id: 99, name: 'Candi Pawon'),
      ]);
      expect(overlay.isEmpty, isTrue);
    });

    test('apply replaces coordinates and xp of matched catalog entries', () {
      final overlay = DestinationOverlay.build([_pawonServer]);
      final applied = overlay.apply(DestinationCatalog.candiPawon);
      expect(applied.latitude, -7.606128);
      expect(applied.longitude, 110.219560);
      expect(applied.xpReward, 200);
      expect(applied.imagePath, DestinationCatalog.candiPawon.imagePath);
    });
  });

  group('Repositories with overlay', () {
    final overlay = DestinationOverlay.build([_pawonServer, _prambananServer]);

    test('exploration pins use server coordinates and include extras', () {
      final repository = ExplorationRepositoryImpl(overlay: overlay);
      final all = repository.getAllDestinations();

      final pawon = all.firstWhere(
        (d) => d.id == DestinationCatalog.candiPawonId,
      );
      expect(pawon.latitude, -7.606128);
      expect(pawon.serverId, 16);
      expect(pawon.checkInRadiusMeters, 100);

      final prambanan = all.firstWhere((d) => d.id == 'srv-3');
      expect(prambanan.name, 'Candi Prambanan');
      expect(prambanan.category, ExplorationCategory.wisataBudaya);
      expect(prambanan.serverId, 3);
    });

    test('exploration without overlay keeps catalog coordinates', () {
      const repository = ExplorationRepositoryImpl();
      final pawon = repository.getDestinationById(
        DestinationCatalog.candiPawonId,
      )!;
      expect(pawon.latitude, DestinationCatalog.candiPawon.latitude);
      expect(pawon.serverId, isNull);
    });

    test('search lists server-only destinations', () {
      final repository = SearchRepository(overlay: overlay);
      final names = repository.getDestinations().map((d) => d.name);
      expect(names, contains('Candi Prambanan'));
    });
  });

  group('DestinationDirectoryNotifier', () {
    test('refresh stores the overlay from the server', () async {
      final container = ProviderContainer(
        overrides: [
          destinationRemoteRepositoryProvider.overrideWithValue(
            _FakeDestinationRepository([_pawonServer]),
          ),
        ],
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(destinationDirectoryProvider.notifier)
          .refresh();

      expect(ok, isTrue);
      expect(
        container
            .read(destinationDirectoryProvider)
            .serverIdFor(DestinationCatalog.candiPawonId),
        16,
      );
    });

    test('refresh keeps the catalog when the server fails', () async {
      final container = ProviderContainer(
        overrides: [
          destinationRemoteRepositoryProvider.overrideWithValue(
            _FakeDestinationRepository(null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(destinationDirectoryProvider.notifier)
          .refresh();

      expect(ok, isFalse);
      expect(container.read(destinationDirectoryProvider).isEmpty, isTrue);
    });
  });
}
