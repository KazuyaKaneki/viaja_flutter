import 'package:flutter/foundation.dart';

/// Whether tests may show built-in sample content. App builds always default
/// to server data and real empty/error states.
class SampleData {
  static const bool _defaultEnabled = false;

  static bool _enabled = _defaultEnabled;

  static bool get enabled => _enabled;

  /// Tests may enable fixtures explicitly when a UI needs populated data.
  @visibleForTesting
  static set enabled(bool value) => _enabled = value;

  @visibleForTesting
  static void reset() => _enabled = _defaultEnabled;
}
