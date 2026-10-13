import 'package:flutter_riverpod/flutter_riverpod.dart';

final currentTimeProvider = Provider<DateTime Function()>((ref) {
  return () => DateTime(2026, 10, 13, 10, 0);
});
