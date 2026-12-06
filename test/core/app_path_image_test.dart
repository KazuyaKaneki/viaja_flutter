import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';

void main() {
  group('AppImagePath', () {
    test('a server URL and a /storage path are remote', () {
      expect(AppImagePath.isRemote('https://viaja.test/storage/a.jpg'), isTrue);
      expect(AppImagePath.isRemote('/storage/avatars/a.jpg'), isTrue);
      expect(AppImagePath.isRemote('assets/images/a.png'), isFalse);
      expect(AppImagePath.isRemote('/data/user/0/cache/a.jpg'), isFalse);
    });

    test('provider loads a /storage path from the server', () {
      final provider = AppImagePath.provider('/storage/avatars/a.jpg');

      expect(provider, isA<NetworkImage>());
      expect(
        (provider! as NetworkImage).url,
        '${ApiConstants.baseUrl}/storage/avatars/a.jpg',
      );
    });

    test('provider points a loopback URL at the configured server', () {
      final provider = AppImagePath.provider(
        'http://127.0.0.1:8000/storage/posts/a.jpg',
      );

      expect(provider, isA<NetworkImage>());
      expect(
        Uri.parse((provider! as NetworkImage).url).path,
        '/storage/posts/a.jpg',
      );
    });

    test(
      'provider returns an asset image for a bundled path and null for empty',
      () {
        expect(AppImagePath.provider('assets/images/a.png'), isA<AssetImage>());
        expect(AppImagePath.provider('   '), isNull);
      },
    );

    test('providerForMeasurement resolves the same server URL off the web', () {
      final display = AppImagePath.provider('/storage/avatars/a.jpg');
      final measure = AppImagePath.providerForMeasurement(
        '/storage/avatars/a.jpg',
      );

      expect(measure, isA<NetworkImage>());
      expect(
        (measure! as NetworkImage).url,
        (display! as NetworkImage).url,
      );
    });
  });

  group('AppImagePath.image', () {
    testWidgets('a server URL is never read as a local file', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AppImagePath.image(
            'http://127.0.0.1:8000/storage/avatars/a.jpg',
            errorBuilder: (context, error, stack) => const Text('broken'),
          ),
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<NetworkImage>());
    });

    testWidgets('AppPathImage shows the fallback for an empty path', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AppPathImage(path: '', fallback: Text('kosong')),
        ),
      );

      expect(find.text('kosong'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });
  });
}
