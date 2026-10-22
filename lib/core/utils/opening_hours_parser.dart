class OpeningHoursParser {
  OpeningHoursParser._();

  static final RegExp _rangePattern = RegExp(
    r'(\d{1,2})[.:](\d{2})\s*[–—-]\s*(\d{1,2})[.:](\d{2})',
  );
  static final RegExp _allDayPattern = RegExp(
    r'24\s*jam',
    caseSensitive: false,
  );

  static bool? isOpenAt(String raw, DateTime time) {
    if (_allDayPattern.hasMatch(raw)) return true;
    final match = _rangePattern.firstMatch(raw);
    if (match == null) return null;
    final start = int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
    final end = int.parse(match.group(3)!) * 60 + int.parse(match.group(4)!);
    final current = time.hour * 60 + time.minute;
    if (start == end) return true;
    if (start < end) return current >= start && current < end;
    return current >= start || current < end;
  }
}
