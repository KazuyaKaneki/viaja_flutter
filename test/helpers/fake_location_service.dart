import 'dart:async';

import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/location_service.dart';

class FakeLocationService implements LocationService {
  LocationAccess access;
  LocationAccess accessAfterRequest;
  bool approximate;
  LocationFix? lastKnown;
  LocationFix? current;

  int requestCount = 0;
  int watchCount = 0;
  final List<LocationAccess> openedSettings = [];

  final StreamController<LocationFix> fixes =
      StreamController<LocationFix>.broadcast();
  final StreamController<bool> serviceEnabled =
      StreamController<bool>.broadcast();

  FakeLocationService({
    this.access = LocationAccess.granted,
    LocationAccess? accessAfterRequest,
    this.approximate = false,
    this.lastKnown,
    this.current,
  }) : accessAfterRequest = accessAfterRequest ?? access;

  static LocationFix gpsFix({
    double latitude = -7.6079,
    double longitude = 110.2038,
    double accuracy = 8,
    bool isMocked = false,
    DateTime? timestamp,
  }) {
    return LocationFix(
      latitude: latitude,
      longitude: longitude,
      accuracyMeters: accuracy,
      isMocked: isMocked,
      timestamp: timestamp ?? DateTime.now(),
      source: LocationSource.gps,
    );
  }

  @override
  Future<LocationAccess> checkAccess() async => access;

  @override
  Future<LocationAccess> requestAccess() async {
    requestCount++;
    access = accessAfterRequest;
    return access;
  }

  @override
  Future<bool> isApproximate() async => approximate;

  @override
  Future<LocationFix?> lastKnownFix() async => lastKnown;

  @override
  Future<LocationFix> currentFix() async {
    final fix = current;
    if (fix == null) throw StateError('no fix');
    return fix;
  }

  @override
  Stream<LocationFix> watchFixes() {
    watchCount++;
    return fixes.stream;
  }

  @override
  Stream<bool> watchServiceEnabled() => serviceEnabled.stream;

  @override
  Future<void> openSettings(LocationAccess access) async {
    openedSettings.add(access);
  }
}
