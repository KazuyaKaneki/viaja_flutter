import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_view_model.g.dart';

@riverpod
class OnboardingViewModel extends _$OnboardingViewModel {
  @override
  int build() {
    return 0; // current page index
  }

  void setPage(int index) {
    state = index;
  }
}
