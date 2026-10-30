import 'package:flutter/foundation.dart';

/// Whether the app may show its built-in sample content (demo event, sample
/// feed posts, sample profile, …) when the server has nothing or cannot be
/// reached.
///
/// On in debug and tests so screens stay explorable offline; off in release
/// builds, where users only see real data and empty or error states.
/// Override with `--dart-define=SAMPLE_DATA=false` to preview the release
/// behaviour in a debug run against a local server.
class SampleData {
  static const bool _defaultEnabled = bool.fromEnvironment(
    'SAMPLE_DATA',
    defaultValue: !kReleaseMode,
  );

  static bool _enabled = _defaultEnabled;

  static bool get enabled => _enabled;

  /// Tests switch sample content off to check the release behaviour.
  @visibleForTesting
  static set enabled(bool value) => _enabled = value;

  @visibleForTesting
  static void reset() => _enabled = _defaultEnabled;
}
