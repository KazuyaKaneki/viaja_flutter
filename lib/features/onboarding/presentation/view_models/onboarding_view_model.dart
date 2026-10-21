import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingViewModel extends Notifier<int> {
  @override
  int build() => 0;

  void setPage(int index) {
    state = index;
  }
}

final onboardingViewModelProvider = NotifierProvider<OnboardingViewModel, int>(
  OnboardingViewModel.new,
);
