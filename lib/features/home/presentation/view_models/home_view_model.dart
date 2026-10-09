import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  HomeState build() => const HomeState();

  void setVariation(HomeVariation variation) {
    state = state.copyWith(
      variation: variation,
      isGpsEnabled: variation != HomeVariation.missingPermission,
    );
  }

  void setNavIndex(int index) {
    state = state.copyWith(selectedNavIndex: index);
  }

  void enableGps() {
    state = state.copyWith(
      variation: HomeVariation.main,
      isGpsEnabled: true,
    );
  }
}

final homeViewModelProvider =
    NotifierProvider<HomeViewModel, HomeState>(HomeViewModel.new);
