class AppNumberFormatter {
  const AppNumberFormatter._();

  static String formatCompact(int count) {
    if (count < 1000) {
      return count.toString();
    }
    final value = count / 1000.0;
    final fixed = value.toStringAsFixed(1);
    if (fixed.endsWith('.0')) {
      return '${value.toInt()}k';
    }
    return '${fixed.replaceAll('.', ',')}k';
  }

  static String formatThousands(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return value < 0 ? '-$buffer' : buffer.toString();
  }

  static String formatDistanceKm(double km) {
    if (km < 1) {
      final meters = ((km * 1000) / 10).round() * 10;
      return '$meters m';
    }
    return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
  }
}
