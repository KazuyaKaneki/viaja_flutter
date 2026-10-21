import 'package:flutter_riverpod/flutter_riverpod.dart';

final leagueClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);
