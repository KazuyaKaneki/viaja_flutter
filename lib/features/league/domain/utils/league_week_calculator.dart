class LeagueWeekCalculator {
  const LeagueWeekCalculator._();

  static DateTime nextReset(DateTime now) {
    var daysUntilMonday = (DateTime.monday + 7 - now.weekday) % 7;
    if (daysUntilMonday == 0) daysUntilMonday = 7;
    return DateTime(now.year, now.month, now.day + daysUntilMonday);
  }

  static Duration timeUntilReset(DateTime now) {
    final remaining = nextReset(now).difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  static String formatTimeLeft(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    if (days > 0) return '$days hari $hours jam';
    if (hours > 0) return '$hours jam $minutes menit';
    return '$minutes menit';
  }

  static String formatResetShort(Duration duration) {
    final days = duration.inDays;
    if (days > 0) return '$days hari lagi';
    final hours = duration.inHours;
    if (hours > 0) return '$hours jam lagi';
    return '${duration.inMinutes} menit lagi';
  }
}
