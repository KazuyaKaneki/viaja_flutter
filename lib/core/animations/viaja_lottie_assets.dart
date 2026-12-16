/// Centralized registry of bundled Lottie JSON animations under
/// `assets/animations/`. All paths are verified bundled assets with no remote
/// runtime dependencies.
class ViajaLottieAssets {
  const ViajaLottieAssets._();

  /// Travel paper-plane loading animation (8.3 KB, Lottie Simple License).
  static const String loadingPaperplane =
      'assets/animations/loading/paperplane_loading.json';

  /// Success checkmark burst animation (12.3 KB, Lottie Simple License).
  static const String successCheck =
      'assets/animations/success/success_check.json';

  /// Connection / error alert animation (4.6 KB, Lottie Simple License).
  static const String connectionError =
      'assets/animations/error/connection_error.json';

  /// Empty list / search no-results animation (36.4 KB, Lottie Simple License).
  static const String emptySearch =
      'assets/animations/empty/no_result_found.json';

  /// Seamless rotating Earth globe for onboarding/travel hero (106.7 KB).
  static const String onboardingGlobe =
      'assets/animations/onboarding/earth_globe.json';

  /// Travel map pin & icons animation (193.7 KB).
  static const String travelMap =
      'assets/animations/onboarding/travel_map.json';

  static const List<String> all = [
    loadingPaperplane,
    successCheck,
    connectionError,
    emptySearch,
    onboardingGlobe,
    travelMap,
  ];
}
