import 'package:viaja_app/core/utils/app_number_formatter.dart';

class JourneyFormatters {
  const JourneyFormatters._();

  static String wholeKm(double km) =>
      AppNumberFormatter.formatThousands(km.floor());

  static String decimal(double value) {
    final rounded = (value * 10).round();
    final whole = AppNumberFormatter.formatThousands(rounded ~/ 10);
    final fraction = rounded % 10;
    return fraction == 0 ? whole : '$whole,$fraction';
  }
}
