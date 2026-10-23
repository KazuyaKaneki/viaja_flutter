import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Wall clock of the mission timer (overridable in tests).
final missionClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final currentTimeProvider = Provider<DateTime Function()>((ref) {
  return () => DateTime(2026, 10, 13, 10, 0);
});
