import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/home/presentation/view_models/daily_mission_view_model.dart';

void main() {
  test('share mission stays incomplete when no new post was created',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(dailyMissionProvider);
    await Future<void>.delayed(Duration.zero);

    final completed = await container
        .read(dailyMissionProvider.notifier)
        .completeShareMissionIfPosted(
          missionId: 'dm-3',
          postIdsBefore: {'a', 'b'},
          postIdsAfter: ['a', 'b'],
        );

    expect(completed, isFalse);
    final mission = container
        .read(dailyMissionProvider)
        .missions
        .firstWhere((m) => m.id == 'dm-3');
    expect(mission.isCompleted, isFalse);
  });

  test('share mission completes when a new post id appears', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(dailyMissionProvider);
    await Future<void>.delayed(Duration.zero);

    final completed = await container
        .read(dailyMissionProvider.notifier)
        .completeShareMissionIfPosted(
          missionId: 'dm-3',
          postIdsBefore: {'a'},
          postIdsAfter: ['new', 'a'],
        );

    expect(completed, isTrue);
    final mission = container
        .read(dailyMissionProvider)
        .missions
        .firstWhere((m) => m.id == 'dm-3');
    expect(mission.isCompleted, isTrue);
  });
}
