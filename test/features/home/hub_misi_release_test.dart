import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/journey/presentation/view_models/journey_view_model.dart';
import 'package:viaja_app/features/league/presentation/providers/league_clock_provider.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

const _region = RegionItem(
  id: 'r',
  name: 'Magelang',
  shortName: 'Magelang',
  missionCount: 1,
);

QuestItem _quest({required int? requiredLevel, int destinationId = 16}) =>
    QuestItem(
      id: 'q$destinationId',
      title: 'Misi Uji',
      subtitle: '',
      xpReward: 100,
      currentProgress: 0,
      maxProgress: 3,
      durationMinutes: 30,
      waypointCount: 3,
      difficulty: MissionDifficulty.medium,
      requiredLevel: requiredLevel,
      destinationId: destinationId,
    );

class _FakeHub extends HubMisiViewModel {
  final List<QuestItem> quests;
  final int level;

  _FakeHub(this.quests, this.level);

  @override
  HubMisiState build() => HubMisiState(
    userLevel: level,
    selectedRegion: _region,
    regions: const [_region],
    regionalQuests: const [],
    isServerBacked: true,
    serverQuests: quests,
  );
}

ProviderContainer _container(List<QuestItem> quests, int level) {
  final container = ProviderContainer(
    overrides: [
      hubMisiViewModelProvider.overrideWith(() => _FakeHub(quests, level)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(SampleData.reset);

  group('level lock in the destination', () {
    final ExplorationDestination destination = const ExplorationRepositoryImpl()
        .getDestinationById(DestinationCatalog.candiBorobudurId)!
        .copyWith(serverId: 16);

    test('a quest above the user level locks the mission', () {
      final container = _container([_quest(requiredLevel: 5)], 2);

      expect(container.read(missionLevelLockProvider(destination)), 5);
    });

    test('a reached level, no level, or no quest leaves it open', () {
      expect(
        _container([
          _quest(requiredLevel: 5),
        ], 5).read(missionLevelLockProvider(destination)),
        isNull,
      );
      expect(
        _container([
          _quest(requiredLevel: null),
        ], 1).read(missionLevelLockProvider(destination)),
        isNull,
      );
      expect(
        _container([
          _quest(requiredLevel: 9, destinationId: 99),
        ], 1).read(missionLevelLockProvider(destination)),
        isNull,
      );
    });
  });

  testWidgets('release Hub hides the sample "Tantangan Borobudur" card', (
    tester,
  ) async {
    SampleData.enabled = false;
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
      overrides: [
        leagueClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 22, 20, 0),
        ),
        streakClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 22, 12, 0),
        ),
        journeyClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 22, 12, 0),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(userProgressProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HubMisiView(showBackButton: false)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tantangan Borobudur'), findsNothing);
    expect(find.text('Lencana: Borobudur Master Kuil'), findsNothing);
  });
}
