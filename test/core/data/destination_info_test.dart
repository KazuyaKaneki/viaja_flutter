import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_info.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/features/exploration/data/mappers/exploration_catalog_mapper.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';

Map<String, dynamic> _everyDay(String start, String end) => {
  for (final day in ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'])
    day: [
      [start, end],
    ],
};

Map<String, dynamic> _serverLawangSewu({Map<String, dynamic>? extra}) => {
  'id': 25,
  'name': 'Lawang Sewu',
  'slug': 'lawang-sewu',
  'latitude': -6.984722,
  'longitude': 110.410833,
  'timezone': 'Asia/Jakarta',
  'opening_hours': _everyDay('08:00', '20:00'),
  'ticket_prices': [
    {'type': 'entry', 'label': 'Dewasa', 'amount': 20000, 'days': 'all'},
    {'type': 'entry', 'label': 'Anak-anak', 'amount': 10000, 'days': 'all'},
    {'type': 'parking_motor', 'label': 'Parkir motor', 'amount': 3000},
  ],
  'ticket_price_min': 10000,
  'access': {
    'vehicles': ['walk', 'motorbike'],
    'public_transport': [
      {
        'mode': 'bus',
        'route': 'BRT Koridor 1',
        'stop': 'Halte Tugu Muda',
        'walk_minutes': 3,
      },
    ],
    'note': null,
  },
  'safety_rules': ['Ikuti jalur tur resmi'],
  'checkin_label': 'Loket utama',
  ...?extra,
};

void main() {
  group('WeeklySchedule', () {
    test('reads server hours and tells open status in local time', () {
      final schedule = WeeklySchedule.fromJson(
        _everyDay('08:00', '20:00'),
        timezone: 'Asia/Jakarta',
      )!;

      // 00:56 WIB on Saturday 24 Oct 2026 is 17:56 UTC on Friday.
      final nightWib = DateTime.utc(2026, 10, 23, 17, 56);
      final noonWib = DateTime.utc(2026, 10, 24, 5);

      expect(schedule.isOpenAt(nightWib), isFalse);
      expect(schedule.isOpenAt(noonWib), isTrue);
      expect(schedule.nextChangeText(nightWib), 'Buka 08.00');
      expect(schedule.nextChangeText(noonWib), 'Tutup 20.00');
      expect(schedule.weekRows(), [('Setiap hari', '08.00–20.00')]);
    });

    test('uses the destination timezone, not the phone timezone', () {
      final schedule = WeeklySchedule.fromJson({
        'sun': <List<String>>[],
        'mon': [
          ['01:00', '05:00'],
        ],
      }, timezone: 'Asia/Jayapura')!;

      // Sunday 23:30 WIB is already Monday 01:30 WIT.
      final instant = DateTime.utc(2026, 10, 25, 16, 30);
      expect(schedule.isOpenAt(instant), isTrue);
      expect(schedule.todayText(instant), '01.00–05.00');
    });

    test('closed and unknown days are told apart', () {
      final schedule = WeeklySchedule.fromJson({
        'mon': <List<String>>[],
        'tue': [
          ['08:00', '12:00'],
          ['13:00', '17:00'],
        ],
      })!;

      final monday = DateTime.utc(2026, 10, 26, 3);
      final wednesday = DateTime.utc(2026, 10, 28, 3);
      expect(schedule.isOpenAt(monday), isFalse);
      expect(schedule.todayText(monday), 'Tutup hari ini');
      expect(schedule.isOpenAt(wednesday), isNull);
      expect(schedule.weekRows()[1], ('Sel', '08.00–12.00, 13.00–17.00'));
      expect(schedule.weekRows()[2], ('Rab', 'Belum ada info'));
    });

    test('parses catalog text written with dots, colons or 24 jam', () {
      final dotted = WeeklySchedule.parseText('Setiap hari, 08.00–20.00')!;
      final colon = WeeklySchedule.parseText('06:30–17:00')!;
      final allDay = WeeklySchedule.parseText('Setiap hari, 24 jam')!;

      final night = DateTime.utc(2026, 10, 23, 17, 56);
      expect(dotted.isOpenAt(night), isFalse);
      expect(colon.rangesOn(1), [const TimeRange(390, 1020)]);
      expect(allDay.isOpenAt(night), isTrue);
      expect(allDay.nextChangeText(night), 'Buka 24 jam');
      expect(WeeklySchedule.parseText('Info di lokasi'), isNull);
    });
  });

  group('DestinationInfo', () {
    test('summarises prices and keeps unknown values as null', () {
      final info = DestinationInfo.fromJson(_serverLawangSewu());
      expect(info.ticketSummary, 'Mulai Rp 10.000');
      expect(info.isFree, isFalse);
      expect(info.access!.publicTransport.single.stop, 'Halte Tugu Muda');
      expect(info.checkInLabel, 'Loket utama');

      final unknown = DestinationInfo.fromJson({
        'opening_hours': null,
        'ticket_prices': null,
        'ticket_price_min': null,
      });
      expect(unknown.schedule, isNull);
      expect(unknown.ticketSummary, isNull);
      expect(unknown.access, isNull);
      expect(unknown.safetyRules, isEmpty);

      final free = DestinationInfo.fromJson({
        'ticket_prices': [
          {'type': 'entry', 'label': 'Tiket masuk', 'amount': 0},
        ],
        'ticket_price_min': 0,
      });
      expect(free.ticketSummary, 'Gratis');
    });

    test('survives a JSON round trip', () {
      final info = DestinationInfo.fromJson(_serverLawangSewu());
      final copy = DestinationInfo.fromJson(info.toJson());
      expect(copy.ticketPriceMin, 10000);
      expect(copy.schedule!.weekRows(), info.schedule!.weekRows());
      expect(copy.prices!.length, 3);
    });

    test('formats rupiah with dot separators', () {
      expect(formatRupiah(5000), 'Rp 5.000');
      expect(formatRupiah(1250000), 'Rp 1.250.000');
      expect(formatRupiah(0), 'Rp 0');
    });
  });

  group('DestinationOverlay', () {
    test('matches catalog entries by slug even when names differ', () {
      final remote = RemoteDestination.fromJson(
        _serverLawangSewu(extra: {'name': 'Gedung Lawang Sewu (Semarang)'}),
      );
      final overlay = DestinationOverlay.build([remote]);

      expect(overlay.forCatalogId(DestinationCatalog.lawangSewuId)?.id, 25);
      expect(overlay.extras, isEmpty);

      final applied = overlay.apply(DestinationCatalog.lawangSewu);
      expect(applied.ticketPrice, 'Mulai Rp 10.000');
      expect(applied.ticketPriceValue, 10000);
      expect(applied.openingHours, '08.00–20.00');
    });

    test('a slug for another catalog entry is not matched by name', () {
      final remote = RemoteDestination.fromJson(
        _serverLawangSewu(extra: {'slug': 'lawang-sewu-baru'}),
      );
      final overlay = DestinationOverlay.build([remote]);
      expect(overlay.forCatalogId(DestinationCatalog.lawangSewuId), isNull);
      expect(overlay.extras.single.id, 25);
    });
  });

  group('Exploration with server info', () {
    ExplorationRepositoryImpl repositoryWith(List<Map<String, dynamic>> rows) {
      return ExplorationRepositoryImpl(
        userLatitude: -6.99,
        userLongitude: 110.42,
        overlay: DestinationOverlay.build(
          rows.map(RemoteDestination.fromJson).toList(),
        ),
        catalogExtras: [
          ExplorationCatalogMapper.fromCatalog(
            DestinationCatalog.lawangSewu,
            null,
          ),
          ExplorationCatalogMapper.fromCatalog(
            DestinationCatalog.kotaLamaSemarang,
            null,
          ),
        ],
      );
    }

    List<ExplorationDestination> search(
      ExplorationRepositoryImpl repository,
      DateTime time, {
      ExplorationFilters filters = const ExplorationFilters(maxRadiusKm: 50),
      ExplorationSortBy sortBy = ExplorationSortBy.distance,
    }) {
      return repository.queryDestinations(
        filters: filters,
        tab: ExplorationTab.nearest,
        sortBy: sortBy,
        currentTime: time,
      );
    }

    test('night is shown as closed and the safety rules come from the server', () {
      final repository = repositoryWith([_serverLawangSewu()]);
      final night = DateTime.utc(2026, 10, 23, 17, 56);
      final lawangSewu = search(
        repository,
        night,
      ).firstWhere((d) => d.id == DestinationCatalog.lawangSewuId);

      expect(lawangSewu.isOpen, isFalse);
      expect(lawangSewu.hasKnownHours, isTrue);
      expect(lawangSewu.ticketPrice, 'Mulai Rp 10.000');
      expect(lawangSewu.safetyRules, ['Ikuti jalur tur resmi']);
      expect(lawangSewu.weatherText, isEmpty);
      expect(lawangSewu.info?.checkInLabel, 'Loket utama');
    });

    test('price filter and cheapest sort skip unknown prices', () {
      final repository = repositoryWith([_serverLawangSewu()]);
      final noon = DateTime.utc(2026, 10, 24, 5);

      final free = search(
        repository,
        noon,
        filters: const ExplorationFilters(maxRadiusKm: 50, maxTicketPrice: 0),
      );
      expect(free.map((d) => d.id), [DestinationCatalog.kotaLamaSemarangId]);

      final cheapest = search(
        repository,
        noon,
        filters: const ExplorationFilters(maxRadiusKm: 100),
        sortBy: ExplorationSortBy.cheapest,
      );
      expect(cheapest.first.id, DestinationCatalog.kotaLamaSemarangId);
      expect(cheapest[1].id, DestinationCatalog.lawangSewuId);
      expect(cheapest.last.ticketPriceValue, isNull);
    });

    test('a price filter can be cleared with copyWith', () {
      const filters = ExplorationFilters(maxTicketPrice: 25000);
      expect(filters.activeFilterCount, 1);
      expect(filters.copyWith(maxTicketPrice: null).maxTicketPrice, isNull);
      expect(filters.copyWith(minRating: 4).maxTicketPrice, 25000);
    });
  });
}
