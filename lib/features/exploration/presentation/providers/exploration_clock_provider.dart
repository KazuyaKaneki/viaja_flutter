import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Wall clock of the mission timer (overridable in tests).
final missionClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Clock for opening hours and check-in times (overridable in tests).
final currentTimeProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);
