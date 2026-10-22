import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:viaja_app/core/location/location_fix.dart';

abstract class LocationService {
  Future<LocationAccess> checkAccess();

  Future<LocationAccess> requestAccess();

  Future<bool> isApproximate();

  Future<LocationFix?> lastKnownFix();

  Future<LocationFix> currentFix();

  Stream<LocationFix> watchFixes();

  Stream<bool> watchServiceEnabled();

  Future<void> openSettings(LocationAccess access);
}

class GeolocatorLocationService implements LocationService {
  static const int distanceFilterMeters = 10;
  static const Duration currentFixTimeout = Duration(seconds: 15);

  const GeolocatorLocationService();

  static LocationFix _toFix(Position position, LocationSource source) {
    return LocationFix(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracy,
      isMocked: position.isMocked,
      timestamp: position.timestamp,
      source: source,
    );
  }

  static LocationAccess _fromPermission(LocationPermission permission) {
    switch (permission) {
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        return LocationAccess.granted;
      case LocationPermission.denied:
        return LocationAccess.denied;
      case LocationPermission.deniedForever:
        return LocationAccess.deniedForever;
      case LocationPermission.unableToDetermine:
        return LocationAccess.unknown;
    }
  }

  Future<LocationAccess> _resolve(
    Future<LocationPermission> Function() permission,
  ) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationAccess.serviceDisabled;
      }
      return _fromPermission(await permission());
    } catch (_) {
      return LocationAccess.unsupported;
    }
  }

  @override
  Future<LocationAccess> checkAccess() => _resolve(Geolocator.checkPermission);

  @override
  Future<LocationAccess> requestAccess() =>
      _resolve(Geolocator.requestPermission);

  @override
  Future<bool> isApproximate() async {
    if (kIsWeb) return false;
    try {
      final status = await Geolocator.getLocationAccuracy();
      return status == LocationAccuracyStatus.reduced;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<LocationFix?> lastKnownFix() async {
    if (kIsWeb) return null;
    try {
      final position = await Geolocator.getLastKnownPosition();
      return position == null
          ? null
          : _toFix(position, LocationSource.lastKnown);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<LocationFix> currentFix() async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: currentFixTimeout,
      ),
    );
    return _toFix(position, LocationSource.gps);
  }

  @override
  Stream<LocationFix> watchFixes() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilterMeters,
      ),
    ).map((position) => _toFix(position, LocationSource.gps));
  }

  @override
  Stream<bool> watchServiceEnabled() {
    if (kIsWeb) return const Stream.empty();
    try {
      return Geolocator.getServiceStatusStream().map(
        (status) => status == ServiceStatus.enabled,
      );
    } catch (_) {
      return const Stream.empty();
    }
  }

  @override
  Future<void> openSettings(LocationAccess access) async {
    try {
      if (access == LocationAccess.serviceDisabled) {
        await Geolocator.openLocationSettings();
      } else if (access == LocationAccess.deniedForever) {
        await Geolocator.openAppSettings();
      }
    } catch (_) {
      // Settings shortcuts are not available on every platform (web).
    }
  }
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => const GeolocatorLocationService(),
);
