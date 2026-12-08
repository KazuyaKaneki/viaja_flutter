import 'package:flutter/widgets.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';

class ExplorationSheetCardDimensions {
  const ExplorationSheetCardDimensions._();

  static const double thumbnailSize = 80.0;
  static const double thumbnailRadius = 12.0;
  static const double placeholderIconSize = 26.0;
  static const double cardRadius = 16.0;
  static const double cardPadding = 10.0;
  static const double cardBottomMargin = 10.0;
  static const double contentGap = 12.0;
  static const double titleFontSize = 14.0;
  static const double subtitleFontSize = 11.0;
  static const double chipFontSize = 10.0;
  static const double titleSubtitleGap = 2.0;
  static const double subtitleChipsGap = 6.0;
  static const double chipGap = 6.0;
  static const double chipHorizontalPadding = 6.0;
  static const double chipVerticalPadding = 2.0;
}

class ExplorationGrayscaleFilter {
  const ExplorationGrayscaleFilter._();

  static const List<double> matrix = <double>[
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];

  static const ColorFilter filter = ColorFilter.matrix(matrix);

  static Widget apply({required bool enabled, required Widget child}) {
    if (!enabled) return child;
    return ColorFiltered(colorFilter: filter, child: child);
  }
}

extension ExplorationDestinationPresentation on ExplorationDestination {
  /// "4,6", or "Baru" while nobody has reviewed the destination.
  String get ratingText => reviewCount == 0
      ? 'Baru'
      : rating.toStringAsFixed(1).replaceAll('.', ',');

  /// [ratingText] with the number of reviews, e.g. "4,6 (12)".
  String get ratingSummary =>
      reviewCount == 0 ? ratingText : '$ratingText ($reviewCountFormatted)';

  String get reviewCountFormatted {
    if (reviewCount >= 1000) {
      final formatted = (reviewCount / 1000)
          .toStringAsFixed(1)
          .replaceAll('.', ',');
      return '${formatted}k';
    }
    return reviewCount.toString();
  }

  String get coordinatesLabel =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  String get checkInCountLabel {
    final count = displayCheckInCount;
    if (count >= 1000) {
      final formatted = (count / 1000)
          .toStringAsFixed(1)
          .replaceAll('.', ',');
      return '${formatted}k check-in';
    }
    return '$count check-in';
  }
}
