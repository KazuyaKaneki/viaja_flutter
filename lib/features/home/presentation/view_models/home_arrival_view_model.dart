import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/home/data/repositories/home_arrival_repository.dart';
import 'package:viaja_app/features/home/domain/models/home_arrival.dart';

class HomeArrivalViewModel extends Notifier<HomeArrival> {
  @override
  HomeArrival build() {
    return ref.read(homeArrivalRepositoryProvider).getCurrentArrival();
  }

  void markCheckedIn() {
    if (state.isCheckedIn) return;
    state = state.copyWith(isCheckedIn: true);
  }

  void setAtDestination(bool isAtDestination) {
    state = state.copyWith(isAtDestination: isAtDestination);
  }

  void arriveAt(CatalogDestination destination) {
    state = ref.read(homeArrivalRepositoryProvider).arrivalAt(destination);
  }

  void leaveDestination() {
    state = ref.read(homeArrivalRepositoryProvider).getCurrentArrival();
  }

  void reset() {
    state = ref.read(homeArrivalRepositoryProvider).getCurrentArrival();
  }
}

final homeArrivalViewModelProvider =
    NotifierProvider<HomeArrivalViewModel, HomeArrival>(
      HomeArrivalViewModel.new,
    );
