import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';

class ExplorationDebugConfig {
  const ExplorationDebugConfig._();

  static const bool _definedEnabled = bool.fromEnvironment(
    'EXPLORATION_DEBUG',
    defaultValue: false,
  );

  /// Available in all Flutter debug builds (`flutter run`) and in builds
  /// explicitly compiled with `--dart-define=EXPLORATION_DEBUG=true`.
  /// Standard release builds always keep this false.
  static bool get isAvailable => kDebugMode || _definedEnabled;
}

class ExplorationDebugState {
  static const List<double> stepOptions = [5.0, 15.0, 50.0, 200.0];

  final bool isEnabled;
  final bool isPanelExpanded;
  final bool tapToMoveEnabled;
  final double stepMeters;
  final bool autoSkipVerification;

  const ExplorationDebugState({
    this.isEnabled = false,
    this.isPanelExpanded = false,
    this.tapToMoveEnabled = true,
    this.stepMeters = 15.0,
    this.autoSkipVerification = false,
  });

  ExplorationDebugState copyWith({
    bool? isEnabled,
    bool? isPanelExpanded,
    bool? tapToMoveEnabled,
    double? stepMeters,
    bool? autoSkipVerification,
  }) {
    return ExplorationDebugState(
      isEnabled: isEnabled ?? this.isEnabled,
      isPanelExpanded: isPanelExpanded ?? this.isPanelExpanded,
      tapToMoveEnabled: tapToMoveEnabled ?? this.tapToMoveEnabled,
      stepMeters: stepMeters ?? this.stepMeters,
      autoSkipVerification: autoSkipVerification ?? this.autoSkipVerification,
    );
  }
}

class ExplorationDebugNotifier extends Notifier<ExplorationDebugState> {
  static const double _metersPerDegreeLat = 111320.0;

  @override
  ExplorationDebugState build() => const ExplorationDebugState();

  void toggleEnabled() {
    if (!ExplorationDebugConfig.isAvailable) return;
    final nextEnabled = !state.isEnabled;
    state = state.copyWith(
      isEnabled: nextEnabled,
      isPanelExpanded: nextEnabled,
    );
  }

  void setEnabled(bool enabled) {
    if (!ExplorationDebugConfig.isAvailable) return;
    state = state.copyWith(
      isEnabled: enabled,
      isPanelExpanded: enabled ? state.isPanelExpanded : false,
    );
  }

  void togglePanel() {
    if (!ExplorationDebugConfig.isAvailable) return;
    final nextExpanded = !state.isPanelExpanded;
    state = state.copyWith(
      isEnabled: nextExpanded ? true : state.isEnabled,
      isPanelExpanded: nextExpanded,
    );
  }

  void setPanelExpanded(bool expanded) {
    if (!ExplorationDebugConfig.isAvailable) return;
    state = state.copyWith(isPanelExpanded: expanded);
  }

  void setTapToMove(bool value) {
    if (!ExplorationDebugConfig.isAvailable) return;
    state = state.copyWith(tapToMoveEnabled: value);
  }

  void setStepMeters(double meters) {
    if (!ExplorationDebugConfig.isAvailable) return;
    state = state.copyWith(stepMeters: meters);
  }

  void setAutoSkipVerification(bool value) {
    if (!ExplorationDebugConfig.isAvailable) return;
    state = state.copyWith(autoSkipVerification: value);
  }

  LatLng teleportTo(double latitude, double longitude) {
    if (kDebugMode) {
      ref.read(userLocationProvider.notifier).simulateAt(latitude, longitude);
    }
    return LatLng(latitude, longitude);
  }

  LatLng teleportNear(
    double latitude,
    double longitude, {
    double offsetMeters = 25.0,
  }) {
    final targetLat = latitude - (offsetMeters / _metersPerDegreeLat);
    return teleportTo(targetLat, longitude);
  }

  LatLng moveByMeters({
    required double northMeters,
    required double eastMeters,
  }) {
    final current = ref.read(userLocationProvider).effectiveFix.latLng;
    final dLat = northMeters / _metersPerDegreeLat;
    final cosLat = math
        .cos(current.latitude * math.pi / 180.0)
        .abs()
        .clamp(0.01, 1.0);
    final dLng = eastMeters / (_metersPerDegreeLat * cosLat);
    return teleportTo(current.latitude + dLat, current.longitude + dLng);
  }

  void resetToRealGps() {
    ref.read(userLocationProvider.notifier).clearSimulation();
  }
}

final explorationDebugProvider =
    NotifierProvider<ExplorationDebugNotifier, ExplorationDebugState>(
      ExplorationDebugNotifier.new,
    );
