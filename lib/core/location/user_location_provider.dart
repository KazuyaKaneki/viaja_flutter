import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/location_service.dart';

enum CheckInLocationIssue {
  permissionDenied,
  serviceDisabled,
  approximate,
  waitingForFix,
  mocked,
  inaccurate,
  stale,
}

extension CheckInLocationIssueMessage on CheckInLocationIssue {
  String get message {
    switch (this) {
      case CheckInLocationIssue.permissionDenied:
        return 'Izinkan akses lokasi untuk check-in.';
      case CheckInLocationIssue.serviceDisabled:
        return 'GPS perangkat mati. Nyalakan lokasi lalu coba lagi.';
      case CheckInLocationIssue.approximate:
        return 'Lokasi masih perkiraan. Aktifkan "Lokasi akurat" untuk Viaja.';
      case CheckInLocationIssue.waitingForFix:
        return 'Sedang mencari sinyal GPS. Coba lagi sebentar.';
      case CheckInLocationIssue.mocked:
        return 'Lokasi palsu terdeteksi. Matikan aplikasi pengubah lokasi.';
      case CheckInLocationIssue.inaccurate:
        return 'Sinyal GPS kurang akurat. Pindah ke area terbuka lalu coba lagi.';
      case CheckInLocationIssue.stale:
        return 'Posisi GPS sudah lama. Coba lagi untuk memperbarui posisi.';
    }
  }
}

class UserLocationState {
  /// Same limit as the server (GamificationController::MAX_CHECK_IN_ACCURACY_METERS).
  static const double maxCheckInAccuracyMeters = 50;
  static const Duration maxFixAge = Duration(minutes: 2);
  static const double demoAccuracyMeters = 5;

  static final LocationFix fallbackFix = LocationFix(
    latitude: DestinationCatalog.simulatedUserLatitude,
    longitude: DestinationCatalog.simulatedUserLongitude,
    timestamp: DateTime.fromMillisecondsSinceEpoch(0),
    source: LocationSource.fallback,
  );

  final LocationAccess access;
  final LocationFix? fix;
  final LocationFix? demoFix;
  final bool isApproximate;

  const UserLocationState({
    this.access = LocationAccess.unknown,
    this.fix,
    this.demoFix,
    this.isApproximate = false,
  });

  /// Position used for distances and the map: demo, then GPS/last known,
  /// then the simulated default.
  LocationFix get effectiveFix => demoFix ?? fix ?? fallbackFix;

  bool get isDemo => demoFix != null;

  bool get isUsingFallback => demoFix == null && fix == null;

  /// A live, unfaked GPS fix accurate enough for check-in (or the debug demo
  /// position). The estimated position never counts, and neither does age:
  /// a fresh fix is read right before the action.
  bool get hasAccurateFix {
    if (demoFix != null) return true;
    final current = fix;
    if (current == null || access != LocationAccess.granted) return false;
    if (isApproximate || !current.isLive || current.isMocked) return false;
    final accuracy = current.accuracyMeters;
    return accuracy != null && accuracy <= maxCheckInAccuracyMeters;
  }

  bool get isBlocked =>
      access == LocationAccess.denied ||
      access == LocationAccess.deniedForever ||
      access == LocationAccess.serviceDisabled;

  CheckInLocationIssue? checkInIssue(DateTime now) {
    if (demoFix != null) return null;
    if (access == LocationAccess.serviceDisabled) {
      return CheckInLocationIssue.serviceDisabled;
    }
    if (access != LocationAccess.granted) {
      return CheckInLocationIssue.permissionDenied;
    }
    if (isApproximate) return CheckInLocationIssue.approximate;
    final current = fix;
    if (current == null || !current.isLive) {
      return CheckInLocationIssue.waitingForFix;
    }
    if (current.isMocked) return CheckInLocationIssue.mocked;
    final accuracy = current.accuracyMeters;
    if (accuracy == null || accuracy > maxCheckInAccuracyMeters) {
      return CheckInLocationIssue.inaccurate;
    }
    if (now.difference(current.timestamp) > maxFixAge) {
      return CheckInLocationIssue.stale;
    }
    return null;
  }

  UserLocationState copyWith({
    LocationAccess? access,
    LocationFix? Function()? fix,
    LocationFix? Function()? demoFix,
    bool? isApproximate,
  }) {
    return UserLocationState(
      access: access ?? this.access,
      fix: fix != null ? fix() : this.fix,
      demoFix: demoFix != null ? demoFix() : this.demoFix,
      isApproximate: isApproximate ?? this.isApproximate,
    );
  }
}

class UserLocationNotifier extends Notifier<UserLocationState> {
  StreamSubscription<LocationFix>? _fixes;
  StreamSubscription<bool>? _serviceStatus;
  bool _watchFailed = false;

  LocationService get _service => ref.read(locationServiceProvider);

  @override
  UserLocationState build() {
    ref.onDispose(() {
      _stopWatching();
      _serviceStatus?.cancel();
    });
    Future.microtask(_bootstrap);
    return const UserLocationState();
  }

  Future<void> _bootstrap() async {
    final access = await _service.checkAccess();
    if (!ref.mounted) return;
    if (access != LocationAccess.unsupported) {
      _serviceStatus ??= _service.watchServiceEnabled().listen(
        (_) => recheck(),
        onError: (Object _) {},
      );
    }
    await _applyAccess(access);
  }

  Future<void> recheck() async {
    final access = await _service.checkAccess();
    if (!ref.mounted) return;
    await _applyAccess(access);
  }

  /// Shows the OS permission dialog, or opens Settings when the dialog can no
  /// longer be shown (permission denied forever, GPS switched off).
  Future<LocationAccess> requestAccess() async {
    var access = await _service.checkAccess();
    if (access == LocationAccess.denied || access == LocationAccess.unknown) {
      access = await _service.requestAccess();
    } else if (access == LocationAccess.deniedForever ||
        access == LocationAccess.serviceDisabled) {
      await _service.openSettings(access);
    }
    if (!ref.mounted) return access;
    _watchFailed = false;
    await _applyAccess(access);
    return access;
  }

  /// Reads a fresh high-accuracy position, used right before a check-in.
  Future<LocationFix?> refreshFix() async {
    final demo = state.demoFix;
    if (demo != null) return demo;
    if (state.access != LocationAccess.granted) {
      await recheck();
      if (!ref.mounted || state.access != LocationAccess.granted) return null;
    }
    try {
      final fix = await _service.currentFix();
      if (!ref.mounted) return fix;
      state = state.copyWith(fix: () => fix);
      _watchFailed = false;
      _startWatching();
      return fix;
    } catch (_) {
      return null;
    }
  }

  /// Debug-only demo position (menu "tiba di destinasi").
  void simulateAt(double latitude, double longitude) {
    if (!kDebugMode) return;
    state = state.copyWith(
      demoFix: () => LocationFix(
        latitude: latitude,
        longitude: longitude,
        accuracyMeters: UserLocationState.demoAccuracyMeters,
        timestamp: DateTime.now(),
        source: LocationSource.demo,
      ),
    );
  }

  void clearSimulation() {
    if (state.demoFix == null) return;
    state = state.copyWith(demoFix: () => null);
  }

  Future<void> _applyAccess(LocationAccess access) async {
    if (access != LocationAccess.granted) {
      _stopWatching();
      state = state.copyWith(access: access, isApproximate: false);
      return;
    }
    final approximate = await _service.isApproximate();
    if (!ref.mounted) return;
    state = state.copyWith(access: access, isApproximate: approximate);
    if (state.fix == null) {
      final lastKnown = await _service.lastKnownFix();
      if (!ref.mounted) return;
      if (lastKnown != null && state.fix == null) {
        state = state.copyWith(fix: () => lastKnown);
      }
    }
    if (!_watchFailed) _startWatching();
  }

  void _startWatching() {
    _fixes ??= _service.watchFixes().listen(
      (fix) => state = state.copyWith(fix: () => fix),
      onError: (Object _) {
        // Stop instead of retrying in a loop; the next requestAccess or
        // refreshFix starts the stream again.
        _watchFailed = true;
        _stopWatching();
        recheck();
      },
    );
  }

  void _stopWatching() {
    _fixes?.cancel();
    _fixes = null;
  }
}

final userLocationProvider =
    NotifierProvider<UserLocationNotifier, UserLocationState>(
      UserLocationNotifier.new,
    );

/// Grid step for [coarseUserLocationProvider]: 0.005 degrees, about 550 m.
const double coarseLocationStepDegrees = 0.005;

LatLng roundToCoarseGrid(LatLng position) {
  double snap(double value) =>
      (value / coarseLocationStepDegrees).round() * coarseLocationStepDegrees;
  return LatLng(snap(position.latitude), snap(position.longitude));
}

/// Effective position rounded to about 550 m. Lists that rebuild their
/// repository (Search, Home recommendations) watch this one so they do not
/// reset on every GPS update.
final coarseUserLocationProvider = Provider<LatLng>((ref) {
  return ref.watch(
    userLocationProvider.select(
      (s) => roundToCoarseGrid(s.effectiveFix.latLng),
    ),
  );
});
