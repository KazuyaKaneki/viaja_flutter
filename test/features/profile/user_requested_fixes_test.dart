import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/category_names_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/auth/data/repositories/session_repository.dart';
import 'package:viaja_app/features/auth/domain/models/auth_result.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_filter_modal.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_header_widget.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_card.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_destinations_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/follower_avatar.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_explorer/profile_explorer_id_card.dart';

void main() {
  group('User requested fixes', () {
    testWidgets('Gambar 1: profile passport photo and follower avatar are 1:1', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  ProfileExplorerIdCard(
                    name: 'Viaja Explorer',
                    username: 'viaja_explorer',
                    levelTitle: 'Level 4 Wanderer',
                    avatarPath: '',
                    coverPath: '',
                    animateMrz: false,
                  ),
                  FollowerAvatar(
                    user: FollowerUser(
                      id: '1',
                      name: 'Ayu',
                      handle: '@ayu',
                      level: 3,
                      avatarPath: '',
                      visitedSpotsCount: 5,
                      isFollowing: false,
                      isFollower: true,
                    ),
                    size: 48,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sizedBoxFinder = find.descendant(
        of: find.byType(ProfileExplorerIdCard),
        matching: find.byWidgetPredicate(
          (w) => w is SizedBox && w.width == 88 && w.height == 88,
        ),
      );
      expect(sizedBoxFinder, findsOneWidget);

      final renderedSize = tester.getSize(sizedBoxFinder);
      expect(renderedSize.width, renderedSize.height);

      final followerAvatarSize = tester.getSize(find.byType(FollowerAvatar));
      expect(followerAvatarSize.width, 48);
      expect(followerAvatarSize.height, 48);
    });

    testWidgets(
      'Gambar 2a: regular user cannot see contributor tools or access ContributorMyDestinationsView',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final requestedPaths = <String>[];

        final mockClient = MockClient((request) async {
          requestedPaths.add(request.url.path);
          if (request.url.path.endsWith('/api/categories')) {
            return http.Response(
              jsonEncode({
                'data': [
                  for (var i = 0; i < kCanonicalDestinationCategoryNames.length; i++)
                    {'id': i + 1, 'name': kCanonicalDestinationCategoryNames[i]},
                ],
              }),
              200,
            );
          }
          if (request.url.path.contains('/api/contributor/')) {
            return http.Response(jsonEncode({'message': 'Forbidden'}), 403);
          }
          return http.Response(jsonEncode({'data': {}}), 200);
        });

        final container = ProviderContainer(
          overrides: [
            sessionRepositoryProvider.overrideWithValue(
              SessionRepository(prefs, InMemorySecureTokenStorage()),
            ),
            apiClientProvider.overrideWithValue(ApiClient(client: mockClient)),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(
              const AuthResult(
                accessToken: 'user-token',
                userId: '10',
                name: 'Penjelajah Biasa',
                email: 'user@viaja.com',
                role: 'user',
              ),
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: ProfileMainView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Ajukan Destinasi'), findsNothing);
        expect(find.text('Destinasi Saya'), findsNothing);
        expect(
          requestedPaths.any((p) => p.contains('/api/contributor/')),
          isFalse,
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: ContributorMyDestinationsView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Akses Ditolak'), findsOneWidget);
        expect(find.text(contributorForbiddenMessage), findsOneWidget);
        expect(find.text('Ajukan Destinasi'), findsNothing);
        expect(
          requestedPaths.any((p) => p.contains('/api/contributor/')),
          isFalse,
        );
      },
    );

    test(
      'Gambar 2b: switching accounts from admin to contributor resets and isolates destinations',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final mockClient = MockClient((request) async {
          final authHeader = request.headers['Authorization'] ?? '';
          if (request.url.path.endsWith('/api/contributor/destinations')) {
            if (authHeader.contains('admin-token')) {
              return http.Response(
                jsonEncode({
                  'data': {
                    'destinations': [
                      {
                        'id': 1,
                        'name': 'Destinasi Milik Admin',
                        'city': 'Semarang',
                        'province': 'Jawa Tengah',
                      },
                    ],
                    'submissions': [],
                  },
                }),
                200,
              );
            }
            if (authHeader.contains('contributor-token')) {
              return http.Response(
                jsonEncode({
                  'data': {
                    'destinations': [],
                    'submissions': [
                      {
                        'id': 9,
                        'action': 'create',
                        'status': 'pending',
                        'name': 'Jepang',
                        'payload': {
                          'name': 'Jepang',
                          'city': 'semarang',
                          'province': 'jawa tengah',
                        },
                      },
                    ],
                  },
                }),
                200,
              );
            }
          }
          if (request.url.path.endsWith('/api/categories')) {
            return http.Response(
              jsonEncode({
                'data': [
                  for (var i = 0; i < kCanonicalDestinationCategoryNames.length; i++)
                    {'id': i + 1, 'name': kCanonicalDestinationCategoryNames[i]},
                ],
              }),
              200,
            );
          }
          if (request.url.path.endsWith('/api/destinations')) {
            return http.Response(
              jsonEncode({'data': [], 'last_page': 1}),
              200,
            );
          }
          if (request.url.path.endsWith('/api/contributor/events') ||
              request.url.path.endsWith('/api/contributor/missions') ||
              request.url.path.endsWith('/api/contributor/destinations/options') ||
              request.url.path.endsWith('/api/facilities')) {
            return http.Response(jsonEncode({'data': []}), 200);
          }
          return http.Response(jsonEncode({'data': {}}), 200);
        });

        final container = ProviderContainer(
          overrides: [
            sessionRepositoryProvider.overrideWithValue(
              SessionRepository(prefs, InMemorySecureTokenStorage()),
            ),
            apiClientProvider.overrideWithValue(ApiClient(client: mockClient)),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(
              const AuthResult(
                accessToken: 'admin-token',
                userId: '1',
                name: 'Admin',
                email: 'admin@viaja.com',
                role: 'admin',
              ),
            );

        container.read(contributorViewModelProvider);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final adminEntries =
            container.read(contributorViewModelProvider).destinations.entries;
        expect(adminEntries.map((e) => e.name), ['Destinasi Milik Admin']);

        await container
            .read(sessionProvider.notifier)
            .signIn(
              const AuthResult(
                accessToken: 'contributor-token',
                userId: '2',
                name: 'Kontributor',
                email: 'contributor@viaja.com',
                role: 'contributor',
              ),
            );
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final contributorEntries =
            container.read(contributorViewModelProvider).destinations.entries;
        expect(contributorEntries.map((e) => e.name), ['Jepang']);
      },
    );

    testWidgets(
      'Gambar 3 & 4: ExplorationFilterModal shows all 15 canonical categories matching Ajukan Destinasi',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: Scaffold(body: ExplorationFilterModal())),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('exploration-category-selector')),
        );
        await tester.pumpAndSettle();

        for (final categoryName in kCanonicalDestinationCategoryNames) {
          expect(find.text(categoryName), findsWidgets);
        }
      },
    );

    testWidgets(
      'Gambar 5: ExplorationListCard shows blue distance, Buka below it, hours, ticket price, and detail category',
      (tester) async {
        const destination = ExplorationDestination(
          id: 'bahrul-ngoding',
          name: 'bahrul ngoding',
          category: 'Wisata Budaya',
          categoryName: 'Budaya & Candi',
          latitude: -7.052,
          longitude: 110.435,
          rating: 0.0,
          reviewCount: 0,
          xpReward: 150,
          isOpen: true,
          openingHours: '08:00 - 17:00 WIB',
          ticketPrice: 'Gratis',
          address: 'sb 2 ppolines',
          description: 'Tempat belajar ngoding.',
          distanceMeters: 30,
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      ExplorationListCard(
                        destination: destination,
                        isFavorite: false,
                        onFavoriteToggle: () {},
                        onDetailTap: () {},
                      ),
                      SizedBox(
                        height: 360,
                        child: ExplorationDetailSheet(
                          destination: destination,
                          isAtLocation: false,
                          sheetController: DraggableScrollableController(),
                          onClose: () {},
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('dari lokasimu'), findsNothing);

        final distanceFinder = find.byKey(
          const ValueKey('list-card-distance-bahrul-ngoding'),
        );
        expect(distanceFinder, findsOneWidget);
        final distanceWidget = tester.widget<Text>(distanceFinder);
        expect(distanceWidget.data, '30 m');
        expect(distanceWidget.style?.color, AppColors.brandBlue);
        expect(distanceWidget.style?.fontSize, 16);

        final bukaFinder = find.descendant(
          of: find.byType(ExplorationListCard),
          matching: find.text('Buka'),
        );
        expect(bukaFinder, findsOneWidget);
        expect(
          tester.getCenter(bukaFinder).dy,
          greaterThan(tester.getCenter(distanceFinder).dy),
        );

        expect(
          find.byKey(const ValueKey('list-card-hours-bahrul-ngoding')),
          findsOneWidget,
        );
        expect(find.text('08:00 - 17:00 WIB'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('list-card-price-bahrul-ngoding')),
          findsOneWidget,
        );
        expect(find.text('Gratis'), findsWidgets);

        expect(
          find.descendant(
            of: find.byType(ExplorationListCard),
            matching: find.text('Budaya & Candi'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(ExplorationDetailSheet),
            matching: find.text('Budaya & Candi'),
          ),
          findsWidgets,
        );
      },
    );

    testWidgets('Gambar 6: ExplorationHeaderWidget removes Total XP pill', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: Scaffold(body: ExplorationHeaderWidget())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Eksplorasi'), findsOneWidget);
      expect(find.textContaining('Total XP'), findsNothing);
    });
  });
}
