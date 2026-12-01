import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/remote_destination.dart';

Map<String, dynamic> _json(Map<String, dynamic> extra) => {
  'id': 31,
  'name': 'Taman Tembalang',
  'latitude': -7.05,
  'longitude': 110.44,
  ...extra,
};

void main() {
  group('RemoteDestination category', () {
    test('reads the first entry of the categories array', () {
      final remote = RemoteDestination.fromJson(
        _json({
          'category_id': 7,
          'categories': [
            {
              'id': 7,
              'name': 'Desa Wisata Adat',
              'icon': 'lucide:house',
              'hex_color': '#8B5CF6',
            },
            {'id': 2, 'name': 'Sejarah & Benteng'},
          ],
        }),
      );

      expect(remote.categoryName, 'Desa Wisata Adat');
      expect(remote.categoryIcon, 'lucide:house');
      expect(remote.categoryHexColor, '#8B5CF6');
    });

    test('still reads the older single category object', () {
      final remote = RemoteDestination.fromJson(
        _json({
          'category': {'id': 3, 'name': 'Bahari & Kepulauan'},
        }),
      );

      expect(remote.categoryName, 'Bahari & Kepulauan');
    });

    test('categories wins over category when both are sent', () {
      final remote = RemoteDestination.fromJson(
        _json({
          'category': {'name': 'Bahari & Kepulauan'},
          'categories': [
            {'name': 'Kuliner'},
          ],
        }),
      );

      expect(remote.categoryName, 'Kuliner');
    });

    test('skips categories without a name, then falls back to category', () {
      final remote = RemoteDestination.fromJson(
        _json({
          'categories': [
            {'id': 1},
            'bukan objek',
          ],
          'category': {'name': 'Kuliner'},
        }),
      );

      expect(remote.categoryName, 'Kuliner');
    });

    test('is empty when the server sends neither', () {
      expect(RemoteDestination.fromJson(_json({})).categoryName, isEmpty);
      expect(
        RemoteDestination.fromJson(_json({'categories': []})).categoryName,
        isEmpty,
      );
    });
  });
}
