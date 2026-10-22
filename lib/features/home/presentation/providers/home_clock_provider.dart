import 'package:flutter_riverpod/flutter_riverpod.dart';

final homeClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});
