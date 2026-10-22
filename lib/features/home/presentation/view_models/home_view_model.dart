import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';

class HomeState {
  final HomeVariation variation;
  final int selectedNavIndex;
  final String activeDestination;
  final bool isGpsEnabled;

  const HomeState({
    this.variation = HomeVariation.main,
    this.selectedNavIndex = 0,
    this.activeDestination = 'Lawang Sewu',
    this.isGpsEnabled = true,
  });

  HomeState copyWith({
    HomeVariation? variation,
    int? selectedNavIndex,
    String? activeDestination,
    bool? isGpsEnabled,
  }) {
    return HomeState(
      variation: variation ?? this.variation,
      selectedNavIndex: selectedNavIndex ?? this.selectedNavIndex,
      activeDestination: activeDestination ?? this.activeDestination,
      isGpsEnabled: isGpsEnabled ?? this.isGpsEnabled,
    );
  }
}

class HomeViewModel extends Notifier<HomeState> {
  @override
  HomeState build() {
    ref.listen<LocationAccess>(
      userLocationProvider.select((s) => s.access),
      (previous, next) => _syncWithLocationAccess(next),
    );
    // Access may already be refused (onboarding asks before Home exists).
    if (ref.read(userLocationProvider).isBlocked) {
      return const HomeState(
        variation: HomeVariation.missingPermission,
        isGpsEnabled: false,
      );
    }
    return const HomeState();
  }

  void _syncWithLocationAccess(LocationAccess access) {
    switch (access) {
      case LocationAccess.granted:
        if (!state.isGpsEnabled) {
          state = state.copyWith(
            variation: HomeVariation.main,
            isGpsEnabled: true,
          );
        }
      case LocationAccess.denied:
      case LocationAccess.deniedForever:
      case LocationAccess.serviceDisabled:
        setVariation(HomeVariation.missingPermission);
      case LocationAccess.unknown:
      case LocationAccess.unsupported:
        break;
    }
  }

  void setVariation(HomeVariation variation) {
    state = state.copyWith(
      variation: variation,
      isGpsEnabled: variation != HomeVariation.missingPermission,
    );
  }

  void setNavIndex(int index) {
    state = state.copyWith(selectedNavIndex: index);
  }

  /// Hides the "GPS belum aktif" state right away and asks the OS for
  /// permission; the access listener switches back when it is refused.
  void enableGps() {
    state = state.copyWith(variation: HomeVariation.main, isGpsEnabled: true);
    ref.read(userLocationProvider.notifier).requestAccess().then((access) {
      if (ref.mounted) _syncWithLocationAccess(access);
    });
  }
}

final homeViewModelProvider = NotifierProvider<HomeViewModel, HomeState>(
  HomeViewModel.new,
);
