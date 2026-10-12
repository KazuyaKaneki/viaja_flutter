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
}
