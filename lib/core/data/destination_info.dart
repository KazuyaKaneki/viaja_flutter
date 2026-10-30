/// Structured visitor info for a destination, as sent by the server
/// (`opening_hours`, `ticket_prices`, `access`, `safety_rules`, ...).
/// Every part is optional: null means the server does not know it yet.
library;

const _weekdayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
const _weekdayLabels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _weekdayNames = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

/// UTC offset in hours of the Indonesian timezones a schedule can use;
/// Indonesia has no daylight saving time.
int utcOffsetHoursFor(String? timezone) {
  switch (timezone) {
    case 'Asia/Makassar':
      return 8;
    case 'Asia/Jayapura':
      return 9;
    default:
      return 7;
  }
}

String timezoneAbbreviation(String? timezone) {
  switch (timezone) {
    case 'Asia/Makassar':
      return 'WITA';
    case 'Asia/Jayapura':
      return 'WIT';
    default:
      return 'WIB';
  }
}

/// "Rp 10.000" style rupiah text.
String formatRupiah(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp $buffer';
}

/// One opening range on a day, in minutes after local midnight.
class TimeRange {
  final int startMinutes;
  final int endMinutes;

  const TimeRange(this.startMinutes, this.endMinutes);

  bool get isAllDay => startMinutes == 0 && endMinutes >= 24 * 60;

  bool contains(int minutes) => minutes >= startMinutes && minutes < endMinutes;

  static String clock(int minutes) {
    final hours = (minutes ~/ 60).toString().padLeft(2, '0');
    final mins = (minutes % 60).toString().padLeft(2, '0');
    return '$hours.$mins';
  }

  String get label => '${clock(startMinutes)}–${clock(endMinutes)}';

  static int? parseClock(String value) {
    final match = RegExp(r'^(\d{1,2})[:.](\d{2})$').firstMatch(value.trim());
    if (match == null) return null;
    final hours = int.parse(match.group(1)!);
    final minutes = int.parse(match.group(2)!);
    if (minutes > 59 || hours > 24 || (hours == 24 && minutes != 0)) {
      return null;
    }
    return hours * 60 + minutes;
  }

  @override
  bool operator ==(Object other) =>
      other is TimeRange &&
      other.startMinutes == startMinutes &&
      other.endMinutes == endMinutes;

  @override
  int get hashCode => Object.hash(startMinutes, endMinutes);
}

/// Weekly opening hours in the destination's local time.
class WeeklySchedule {
  /// Ranges per ISO weekday (1 = Monday). A missing day is unknown,
  /// an empty list means closed that day.
  final Map<int, List<TimeRange>> days;
  final String timezone;

  const WeeklySchedule({required this.days, this.timezone = 'Asia/Jakarta'});

  /// Reads the server's `{"mon": [["08:00","20:00"]], ...}` shape.
  static WeeklySchedule? fromJson(dynamic json, {String? timezone}) {
    if (json is! Map) return null;
    final days = <int, List<TimeRange>>{};
    for (var index = 0; index < _weekdayKeys.length; index++) {
      final raw = json[_weekdayKeys[index]];
      if (raw is! List) continue;
      final ranges = <TimeRange>[];
      for (final range in raw) {
        if (range is! List || range.length != 2) continue;
        final start = TimeRange.parseClock(range[0].toString());
        final end = TimeRange.parseClock(range[1].toString());
        if (start != null && end != null && start < end) {
          ranges.add(TimeRange(start, end));
        }
      }
      days[index + 1] = ranges;
    }
    if (days.isEmpty) return null;
    return WeeklySchedule(days: days, timezone: timezone ?? 'Asia/Jakarta');
  }

  /// Reads catalog text such as "Setiap hari, 08.00–20.00", "06:30–17:00"
  /// or "Setiap hari, 24 jam"; null when the text has no hours.
  static WeeklySchedule? parseText(String raw, {String? timezone}) {
    final text = raw.toLowerCase();
    TimeRange? range;
    if (text.contains('24 jam')) {
      range = const TimeRange(0, 24 * 60);
    } else {
      final match = RegExp(r'(\d{1,2}[:.]\d{2})\s*[–-]\s*(\d{1,2}[:.]\d{2})')
          .firstMatch(text);
      if (match == null) return null;
      final start = TimeRange.parseClock(match.group(1)!);
      final end = TimeRange.parseClock(match.group(2)!);
      if (start == null || end == null || start >= end) return null;
      range = TimeRange(start, end);
    }
    return WeeklySchedule(
      days: {
        for (var day = 1; day <= 7; day++) day: [range],
      },
      timezone: timezone ?? 'Asia/Jakarta',
    );
  }

  Map<String, dynamic> toJson() => {
    for (final entry in days.entries)
      _weekdayKeys[entry.key - 1]: [
        for (final range in entry.value)
          [
            TimeRange.clock(range.startMinutes).replaceAll('.', ':'),
            TimeRange.clock(range.endMinutes).replaceAll('.', ':'),
          ],
      ],
  };

  /// The instant expressed as wall-clock time at the destination.
  DateTime localTime(DateTime instant) =>
      instant.toUtc().add(Duration(hours: utcOffsetHoursFor(timezone)));

  List<TimeRange>? rangesOn(int weekday) => days[weekday];

  /// True or false when the day is known, null when it is not.
  bool? isOpenAt(DateTime instant) {
    final local = localTime(instant);
    final ranges = days[local.weekday];
    if (ranges == null) return null;
    final minutes = local.hour * 60 + local.minute;
    return ranges.any((range) => range.contains(minutes));
  }

  static String dayText(List<TimeRange>? ranges) {
    if (ranges == null) return 'Belum ada info';
    if (ranges.isEmpty) return 'Tutup';
    if (ranges.length == 1 && ranges.first.isAllDay) return '24 jam';
    return ranges.map((range) => range.label).join(', ');
  }

  /// Hours for the day of [instant], e.g. "08.00–20.00"; null when unknown.
  String? todayText(DateTime instant) {
    final ranges = days[localTime(instant).weekday];
    if (ranges == null) return null;
    if (ranges.isEmpty) return 'Tutup hari ini';
    return dayText(ranges);
  }

  bool get isEveryDayKnown => days.length == 7;

  bool get isSameEveryDay {
    if (!isEveryDayKnown) return false;
    final first = days[1]!;
    return days.values.every(
      (ranges) =>
          ranges.length == first.length &&
          List.generate(
            ranges.length,
            (i) => ranges[i] == first[i],
          ).every((same) => same),
    );
  }

  /// Rows for a weekly table: one "Setiap hari" row when every day matches.
  List<(String, String)> weekRows() {
    if (isSameEveryDay) return [('Setiap hari', dayText(days[1]))];
    return [
      for (var day = 1; day <= 7; day++)
        (_weekdayLabels[day - 1], dayText(days[day])),
    ];
  }

  /// "Tutup 20.00" while open, "Buka 08.00" / "Buka besok 08.00" /
  /// "Buka Senin 08.00" while closed; null when it cannot be told.
  String? nextChangeText(DateTime instant) {
    final local = localTime(instant);
    final minutes = local.hour * 60 + local.minute;
    final today = days[local.weekday];
    if (today == null) return null;
    for (final range in today) {
      if (range.contains(minutes)) {
        if (range.isAllDay) return 'Buka 24 jam';
        return 'Tutup ${TimeRange.clock(range.endMinutes)}';
      }
    }
    for (final range in today) {
      if (range.startMinutes > minutes) {
        return 'Buka ${TimeRange.clock(range.startMinutes)}';
      }
    }
    for (var offset = 1; offset <= 7; offset++) {
      final weekday = (local.weekday - 1 + offset) % 7 + 1;
      final ranges = days[weekday];
      if (ranges == null) return null;
      if (ranges.isEmpty) continue;
      final start = TimeRange.clock(ranges.first.startMinutes);
      if (offset == 1) return 'Buka besok $start';
      return 'Buka ${_weekdayNames[weekday - 1]} $start';
    }
    return null;
  }
}

class PriceItem {
  final String type;
  final String label;
  final int amount;
  final String days;
  final String? note;

  const PriceItem({
    required this.type,
    required this.label,
    required this.amount,
    this.days = 'all',
    this.note,
  });

  bool get isEntry => type == 'entry';

  String get amountText => amount == 0 ? 'Gratis' : formatRupiah(amount);

  String? get daysText {
    switch (days) {
      case 'weekday':
        return 'Hari kerja';
      case 'weekend':
        return 'Akhir pekan';
      default:
        return null;
    }
  }

  static PriceItem? fromJson(dynamic json) {
    if (json is! Map) return null;
    final amount = json['amount'];
    final label = json['label']?.toString().trim() ?? '';
    if (amount is! num || label.isEmpty) return null;
    return PriceItem(
      type: json['type']?.toString() ?? 'other',
      label: label,
      amount: amount.toInt(),
      days: json['days']?.toString() ?? 'all',
      note: _text(json['note']),
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'label': label,
    'amount': amount,
    'days': days,
    'note': note,
  };
}

class PublicTransportOption {
  final String mode;
  final String? route;
  final String? stop;
  final int? walkMinutes;

  const PublicTransportOption({
    required this.mode,
    this.route,
    this.stop,
    this.walkMinutes,
  });

  String get modeLabel {
    switch (mode) {
      case 'bus':
        return 'Bus';
      case 'train':
        return 'Kereta';
      case 'ferry':
        return 'Kapal';
      case 'angkot':
        return 'Angkot';
      case 'ojek':
        return 'Ojek';
      default:
        return mode;
    }
  }

  static PublicTransportOption? fromJson(dynamic json) {
    if (json is! Map || json['mode'] == null) return null;
    final walk = json['walk_minutes'];
    return PublicTransportOption(
      mode: json['mode'].toString(),
      route: _text(json['route']),
      stop: _text(json['stop']),
      walkMinutes: walk is num ? walk.toInt() : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'mode': mode,
    'route': route,
    'stop': stop,
    'walk_minutes': walkMinutes,
  };
}

class AccessInfo {
  final List<String> vehicles;
  final List<PublicTransportOption> publicTransport;
  final String? note;

  const AccessInfo({
    this.vehicles = const [],
    this.publicTransport = const [],
    this.note,
  });

  bool get isEmpty =>
      vehicles.isEmpty && publicTransport.isEmpty && (note ?? '').isEmpty;

  static String vehicleLabel(String vehicle) {
    switch (vehicle) {
      case 'walk':
        return 'Jalan kaki';
      case 'bicycle':
        return 'Sepeda';
      case 'motorbike':
        return 'Motor';
      case 'car':
        return 'Mobil';
      case 'boat':
        return 'Perahu';
      default:
        return vehicle;
    }
  }

  static AccessInfo? fromJson(dynamic json) {
    if (json is! Map) return null;
    final vehicles = json['vehicles'];
    final transport = json['public_transport'];
    final info = AccessInfo(
      vehicles: vehicles is List
          ? vehicles.map((v) => v.toString()).toList()
          : const [],
      publicTransport: transport is List
          ? transport
                .map(PublicTransportOption.fromJson)
                .whereType<PublicTransportOption>()
                .toList()
          : const [],
      note: _text(json['note']),
    );
    return info.isEmpty ? null : info;
  }

  Map<String, dynamic> toJson() => {
    'vehicles': vehicles,
    'public_transport': publicTransport.map((p) => p.toJson()).toList(),
    'note': note,
  };
}

class DestinationInfo {
  final String? slug;
  final String timezone;
  final WeeklySchedule? schedule;
  final String? hoursNote;

  /// Null when prices are unknown; may hold only parking or permit fees.
  final List<PriceItem>? prices;

  /// Cheapest entry price: 0 when free, null when unknown.
  final int? ticketPriceMin;
  final AccessInfo? access;
  final List<String> safetyRules;
  final String? emergencyContact;
  final String? bestTime;
  final int? visitDurationMinutes;
  final String? checkInLabel;
  final DateTime? infoVerifiedAt;

  /// Route facts already on the server: difficulty ("Sedang"), time on the
  /// route ("3-4 Jam") and elevation in metres above sea level.
  final String? difficulty;
  final String? routeTime;
  final int? elevationMeters;

  const DestinationInfo({
    this.slug,
    this.timezone = 'Asia/Jakarta',
    this.schedule,
    this.hoursNote,
    this.prices,
    this.ticketPriceMin,
    this.access,
    this.safetyRules = const [],
    this.emergencyContact,
    this.bestTime,
    this.visitDurationMinutes,
    this.checkInLabel,
    this.infoVerifiedAt,
    this.difficulty,
    this.routeTime,
    this.elevationMeters,
  });

  bool get isFree => ticketPriceMin == 0;

  /// Short hours text for cards: the daily range when every day is the
  /// same, otherwise the hours of the day of [now]; null when unknown.
  String? hoursText(DateTime now) {
    final schedule = this.schedule;
    if (schedule == null) return null;
    if (schedule.isSameEveryDay) {
      return WeeklySchedule.dayText(schedule.rangesOn(1));
    }
    return schedule.todayText(now);
  }

  /// "Gratis", "Mulai Rp 10.000" or null when the entry price is unknown.
  String? get ticketSummary {
    final min = ticketPriceMin;
    if (min == null) return null;
    if (min == 0) return 'Gratis';
    final entries = (prices ?? const []).where((p) => p.isEntry).length;
    return entries > 1 ? 'Mulai ${formatRupiah(min)}' : formatRupiah(min);
  }

  factory DestinationInfo.fromJson(Map<String, dynamic> json) {
    final timezone = _text(json['timezone']) ?? 'Asia/Jakarta';
    final rawPrices = json['ticket_prices'];
    final rules = json['safety_rules'];
    final duration = json['visit_duration_minutes'];
    final priceMin = json['ticket_price_min'];
    return DestinationInfo(
      slug: _text(json['slug']),
      timezone: timezone,
      schedule: WeeklySchedule.fromJson(
        json['opening_hours'],
        timezone: timezone,
      ),
      hoursNote: _text(json['hours_note']),
      prices: rawPrices is List
          ? rawPrices.map(PriceItem.fromJson).whereType<PriceItem>().toList()
          : null,
      ticketPriceMin: priceMin is num
          ? priceMin.toInt()
          : int.tryParse('${priceMin ?? ''}'),
      access: AccessInfo.fromJson(json['access']),
      safetyRules: rules is List
          ? rules
                .map((rule) => rule.toString().trim())
                .where((rule) => rule.isNotEmpty)
                .toList()
          : const [],
      emergencyContact: _text(json['emergency_contact']),
      bestTime: _text(json['best_time']),
      visitDurationMinutes: duration is num ? duration.toInt() : null,
      checkInLabel: _text(json['checkin_label']),
      infoVerifiedAt: DateTime.tryParse('${json['info_verified_at'] ?? ''}'),
      difficulty: _text(json['difficulty']),
      routeTime: _text(json['estimated_time']),
      elevationMeters: json['elevation'] is num
          ? (json['elevation'] as num).toInt()
          : int.tryParse('${json['elevation'] ?? ''}'),
    );
  }

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'timezone': timezone,
    'opening_hours': schedule?.toJson(),
    'hours_note': hoursNote,
    'ticket_prices': prices?.map((p) => p.toJson()).toList(),
    'ticket_price_min': ticketPriceMin,
    'access': access?.toJson(),
    'safety_rules': safetyRules,
    'emergency_contact': emergencyContact,
    'best_time': bestTime,
    'visit_duration_minutes': visitDurationMinutes,
    'checkin_label': checkInLabel,
    'info_verified_at': infoVerifiedAt?.toIso8601String(),
    'difficulty': difficulty,
    'estimated_time': routeTime,
    'elevation': elevationMeters,
  };
}

String? _text(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}
