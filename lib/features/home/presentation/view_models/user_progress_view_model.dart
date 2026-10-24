import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';

class UserProgressNotifier extends Notifier<UserProgress> {
  /// Before the server progress arrives: the sample level in debug, a
  /// fresh account (0 XP) in release.
  static UserProgress get initial => SampleData.enabled
      ? const UserProgress()
      : UserProgress.fromTotalXp(0);

  @override
  UserProgress build() {
    return initial;
  }

  void addXp(int xp) {
    if (xp <= 0) return;
    final next = UserProgress.fromTotalXp(
      state.totalXp + xp,
      weeklyXp: state.weeklyXp + xp,
    );
    state = next.copyWith(isFromServer: state.isFromServer);
  }

  /// Applies a server check-in: the server total when given, otherwise the
  /// awarded XP on top of the local total.
  void applyCheckInXp({required int awarded, int? newTotalXp}) {
    if (newTotalXp == null) {
      addXp(awarded);
      return;
    }
    state = UserProgress.fromTotalXp(
      newTotalXp,
      weeklyXp: state.weeklyXp + awarded,
    ).copyWith(isFromServer: true);
  }

  void applyServerProgress(UserProgress progress) {
    state = progress;
  }

  void reset() {
    state = initial;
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
