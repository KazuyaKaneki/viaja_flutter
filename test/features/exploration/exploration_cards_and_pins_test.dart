import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_near.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_popular.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';

const _canonical15Categories = [
  'Gunung & Pendakian',
  'Bahari & Kepulauan',
  'Budaya & Candi',
  'Kuliner Nusantara',
  'Hutan Lindung & Rimba',
  'Danau & Air Terjun',
  'Desa Wisata Adat',
  'Gua & Formasi Karst',
  'Taman Nasional Satwa',
  'Sejarah & Benteng',
  'Pemandian Air Panas',
  'Pulau Eksotis Terluar',
  'Savana & Padang Stepa',
  'Ekowisata Mangrove',
  'Agrowisata Perkebunan',
];

ExplorationDestination _sampleDestination({
  String id = 'waduk-1',
  String? categoryName = 'Hutan Lindung & Rimba',
  int checkInCount = 14,
}) {
  return ExplorationDestination(
    id: id,
    name: 'Titik Kumpul Bersama King Bahrul',
    category: 'Gunung & Pendakian',
    categoryName: categoryName,
    latitude: -7.0527,
    longitude: 110.4354,
    rating: 4.7,
    reviewCount: 12,
    xpReward: 150,
    isOpen: true,
    openingHours: '24 jam',
    ticketPrice: 'Gratis',
    address: 'Waduk Undip',
    description: 'Lokasi berkumpul dan eksplorasi area Undip.',
    checkInCount: checkInCount,
  );
}

void main() {
  test('all 15 canonical categories resolve to distinct map pin icons', () {
    expect(_canonical15Categories.length, 15);
    final resolvedIcons = <IconData>{};
    for (final categoryName in _canonical15Categories) {
      final style = ExplorationCategoryPinStyle.resolve(
        _sampleDestination(categoryName: categoryName),
      );
      resolvedIcons.add(style.icon);
    }
    expect(
      resolvedIcons.length,
      _canonical15Categories.length,
      reason: 'Every canonical category should have its own distinct pin icon',
    );
  });

  test('RemoteDestination parses visited_by_users_count for check-ins', () {
    final remote = RemoteDestination.fromJson({
      'id': 42,
      'name': 'Waduk Undip',
      'visited_by_users_count': 27,
    });
    expect(remote.visitsCount, 27);
  });

  testWidgets(
    'ExplorationListCard displays share button, bottom-left coordinates badge, and check-in count',
    (tester) async {
      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText = (call.arguments as Map)['text']?.toString();
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      final dest = _sampleDestination(checkInCount: 14);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ExplorationListCard(
                destination: dest,
                isFavorite: false,
                onFavoriteToggle: () {},
                onDetailTap: () {},
              ),
            ),
          ),
        ),
      );

      final shareBtn = find.byKey(
        ValueKey('list-card-share-button-${dest.id}'),
      );
      final favBtn = find.byKey(
        ValueKey('list-card-favorite-button-${dest.id}'),
      );
      final coordsPill = find.byKey(ValueKey('list-card-coords-${dest.id}'));
      final checkinsMeta = find.byKey(
        ValueKey('list-card-checkins-${dest.id}'),
      );

      expect(shareBtn, findsOneWidget);
      expect(favBtn, findsOneWidget);
      expect(coordsPill, findsOneWidget);
      expect(checkinsMeta, findsOneWidget);
      expect(find.text('-7.0527, 110.4354'), findsOneWidget);
      expect(find.text('14 check-in'), findsOneWidget);

      // Share button sits directly to the left of the Heart button.
      expect(
        tester.getCenter(shareBtn).dx,
        lessThan(tester.getCenter(favBtn).dx),
      );

      await tester.tap(shareBtn);
      await tester.pump();
      expect(copiedText, contains('Titik Kumpul Bersama King Bahrul'));
      expect(
        find.text('Info destinasi disalin. Tempel untuk membagikan.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'ExplorationSheetCardNear and ExplorationSheetCardPopular show share button, coordinates label, and check-in count',
    (tester) async {
      final dest = _sampleDestination(checkInCount: 8);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ExplorationSheetCardNear(
                  destination: dest,
                  onTap: () {},
                  onFavoriteTap: () {},
                ),
                ExplorationSheetCardPopular(
                  destination: dest,
                  rank: 1,
                  isFavorite: true,
                  onTap: () {},
                  onFavoriteTap: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        find.byKey(ValueKey('sheet-card-share-button-${dest.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('sheet-card-coords-${dest.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('sheet-card-checkins-${dest.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('popular-sheet-card-share-button-${dest.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('popular-sheet-card-coords-${dest.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('popular-sheet-card-checkins-${dest.id}')),
        findsOneWidget,
      );
      expect(find.text('-7.0527, 110.4354'), findsNWidgets(2));
      expect(find.text('8 check-in'), findsNWidgets(2));
    },
  );

  test('ContributorViewModel.proposeDestination refreshes destinationDirectoryProvider so Exploration updates immediately', () async {
    SharedPreferences.setMockInitialValues({});
    final serverDestinations = <Map<String, dynamic>>[];
    final mockClient = MockClient((request) async {
      final path = request.url.path;
      if (path == '/api/contributor/destinations' && request.method == 'POST') {
        serverDestinations.add({
          'id': 901,
          'name': 'testing',
          'city': 'semarang',
          'province': 'jawa tengah',
          'latitude': -7.0527,
          'longitude': 110.4354,
          'categories': [
            {'id': 1, 'name': 'Gunung & Pendakian'},
          ],
        });
        return http.Response(
          jsonEncode({'message': 'Created successfully.', 'data': {}}),
          201,
        );
      }
      if (path == '/api/destinations') {
        return http.Response(
          jsonEncode({'data': serverDestinations, 'last_page': 1}),
          200,
        );
      }
      if (path == '/api/contributor/destinations' && request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'data': {'destinations': serverDestinations, 'submissions': []},
          }),
          200,
        );
      }
      if (path == '/api/contributor/events' ||
          path == '/api/contributor/missions' ||
          path == '/api/categories') {
        return http.Response(jsonEncode({'data': []}), 200);
      }
      return http.Response(jsonEncode({'data': {}}), 200);
    });

    final container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(ApiClient(client: mockClient)),
      ],
    );
    addTearDown(container.dispose);

    container.listen(destinationDirectoryProvider, (_, _) {});
    final sub = container.listen(explorationViewModelProvider, (_, _) {});
    addTearDown(sub.close);
    container
        .read(explorationPickedRegionProvider.notifier)
        .selectById(ExplorationRegions.allRegionId);
    // Fixtures live in Java while the simulated fallback location is in
    // Sulawesi; lift the default 50 km radius so the proposed destination
    // can appear in the exploration list.
    container
        .read(explorationViewModelProvider.notifier)
        .applyFilters(const ExplorationFilters());
    await pumpEventQueue();
    expect(
      container
          .read(explorationViewModelProvider)
          .destinations
          .any((d) => d.name == 'testing'),
      isFalse,
    );

    final error = await container
        .read(contributorViewModelProvider.notifier)
        .proposeDestination({
          'category_id': 1,
          'category_ids': [1],
          'name': 'testing',
          'latitude': -7.0527,
          'longitude': 110.4354,
        });

    expect(error, isNull);
    await pumpEventQueue();
    expect(
      container
          .read(explorationViewModelProvider)
          .destinations
          .any((d) => d.name == 'testing'),
      isTrue,
    );
  });
}
