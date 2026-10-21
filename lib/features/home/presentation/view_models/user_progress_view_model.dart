import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';

class UserProgressNotifier extends Notifier<UserProgress> {
  @override
  UserProgress build() {
    return const UserProgress();
  }

  void addXp(int xp) {
    if (xp <= 0) return;

    int newCurrentXp = state.currentXp + xp;
    final int newWeeklyXp = state.weeklyXp + xp;
    int newLevel = state.level;
    int currentNextLevelXp = state.nextLevelXp;

    while (newCurrentXp >= currentNextLevelXp) {
      newCurrentXp -= currentNextLevelXp;
      newLevel += 1;
      currentNextLevelXp = 5000 + (newLevel - 14) * xpPerLevelIncrement;
    }

    state = state.copyWith(
      currentXp: newCurrentXp,
      nextLevelXp: currentNextLevelXp,
      weeklyXp: newWeeklyXp,
      level: newLevel,
    );
  }

  void reset() {
    state = const UserProgress();
  }

  void applyScenario(EventDemoScenario scenario) {
    reset();
    switch (scenario) {
      case EventDemoScenario.awal:
      case EventDemoScenario.selesaiPeserta:
      case EventDemoScenario.selesaiTanpaPemenang:
        break;

      case EventDemoScenario.satuKunci:
      case EventDemoScenario.selesaiPemegangKunci:
        addXp(xpPerKey);
        break;

      case EventDemoScenario.duaKunci:
        addXp(xpPerKey * 2);
        break;

      case EventDemoScenario.tigaKunci:
      case EventDemoScenario.selesaiPemenang:
        addXp(xpPerKey * 3);
        break;

      case EventDemoScenario.selesaiXpSudahDiklaim:
        addXp(xpPerKey * 3 + 500);
        break;
    }
  }
}

final userProgressProvider =
    NotifierProvider<UserProgressNotifier, UserProgress>(
      UserProgressNotifier.new,
    );
