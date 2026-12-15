import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/widgets/app_image_crop_screen.dart';

Future<Uint8List> _makeTestPng({int width = 120, int height = 80}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(
    recorder,
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
  );
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = const Color(0xFF0286C9),
  );
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width / 2, height / 2),
    Paint()..color = const Color(0xFFF59E0B),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return byteData!.buffer.asUint8List();
}

void main() {
  group('CropViewportMath', () {
    test('rotatedSize swaps dimensions on odd quarter turns', () {
      const size = Size(200, 100);
      expect(CropViewportMath.rotatedSize(size, 0), const Size(200, 100));
      expect(CropViewportMath.rotatedSize(size, 1), const Size(100, 200));
      expect(CropViewportMath.rotatedSize(size, 2), const Size(200, 100));
      expect(CropViewportMath.rotatedSize(size, 3), const Size(100, 200));
    });

    test('computeCropRect centers rectangle matching aspect ratio', () {
      final rect = CropViewportMath.computeCropRect(
        const Size(400, 600),
        1.0,
        padding: 20,
      );
      expect(rect.width, 360);
      expect(rect.height, 360);
      expect(rect.center, const Offset(200, 300));
    });

    test('computeBaseScale always covers cropRect without blank edges', () {
      final cropRect = const Rect.fromLTWH(20, 20, 200, 200);
      final scale = CropViewportMath.computeBaseScale(
        const Size(400, 200),
        cropRect,
      );
      expect(scale, 1.0);
    });

    test('clampOffset restricts pan within scaled image bounds', () {
      final cropRect = const Rect.fromLTWH(0, 0, 200, 200);
      final clamped = CropViewportMath.clampOffset(
        offset: const Offset(150, -90),
        rotatedImageSize: const Size(400, 200),
        cropRect: cropRect,
        totalScale: 1.0,
      );
      expect(clamped, const Offset(100, 0));
    });

    test('computeExportSize caps longest side to maxOutputDimension', () {
      final result = CropViewportMath.computeExportSize(
        cropRect: const Rect.fromLTWH(0, 0, 300, 300),
        totalScale: 0.15,
        maxOutputDimension: 800,
      );
      expect(result.width, 800);
      expect(result.height, 800);
    });
  });

  group('AppImageCropScreen widget', () {
    testWidgets(
      'standard mode shows presets, Putar 90°, Reset, and exports square PNG after 1:1 + rotate',
      (tester) async {
        final pngBytes = await tester.runAsync(
          () => _makeTestPng(width: 160, height: 80),
        );
        Uint8List? exportedBytes;
        String? poppedResult;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      poppedResult = await Navigator.of(context).push<String>(
                        MaterialPageRoute<String>(
                          builder: (_) => AppImageCropScreen(
                            sourcePath: 'memory://sample.png',
                            initialBytes: pngBytes,
                            onSaveBytes: (bytes) async {
                              exportedBytes = bytes;
                              return '/tmp/cropped.png';
                            },
                          ),
                        ),
                      );
                    },
                    child: const Text('Open Cropper'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Cropper'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Asli'), findsOneWidget);
        expect(find.text('1:1'), findsOneWidget);
        expect(find.text('4:5'), findsOneWidget);
        expect(find.text('4:3'), findsOneWidget);
        expect(find.text('16:9'), findsOneWidget);
        expect(find.text('Putar 90°'), findsOneWidget);
        expect(find.text('Reset'), findsOneWidget);
        expect(find.text('Gunakan'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('crop-rotate-button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('crop-preset-square')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('crop-confirm-button')));
        await tester.pump();
        await tester.runAsync(() async {
          final deadline = DateTime.now().add(const Duration(seconds: 5));
          while (exportedBytes == null && DateTime.now().isBefore(deadline)) {
            await Future<void>.delayed(const Duration(milliseconds: 20));
          }
        });
        await tester.pumpAndSettle();

        expect(poppedResult, '/tmp/cropped.png');
        expect(exportedBytes, isNotNull);

        await tester.runAsync(() async {
          final codec = await ui.instantiateImageCodec(exportedBytes!);
          final frame = await codec.getNextFrame();
          expect(frame.image.width, frame.image.height);
          frame.image.dispose();
          codec.dispose();
        });
      },
    );

    testWidgets(
      'circular avatar mode hides multi-ratio preset chips and exports 1:1',
      (tester) async {
        final pngBytes = await tester.runAsync(
          () => _makeTestPng(width: 160, height: 100),
        );
        Uint8List? exportedBytes;

        await tester.pumpWidget(
          MaterialApp(
            home: AppImageCropScreen(
              sourcePath: 'memory://avatar.png',
              initialBytes: pngBytes,
              isCircular: true,
              title: 'Atur Foto Profil',
              onSaveBytes: (bytes) async {
                exportedBytes = bytes;
                return '/tmp/avatar_cropped.png';
              },
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Atur Foto Profil'), findsOneWidget);
        expect(find.text('Asli'), findsNothing);
        expect(find.text('16:9'), findsNothing);
        expect(find.text('Putar 90°'), findsOneWidget);
        expect(find.text('Reset'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('crop-confirm-button')));
        await tester.pump();
        await tester.runAsync(() async {
          final deadline = DateTime.now().add(const Duration(seconds: 5));
          while (exportedBytes == null && DateTime.now().isBefore(deadline)) {
            await Future<void>.delayed(const Duration(milliseconds: 20));
          }
        });
        await tester.pumpAndSettle();

        expect(exportedBytes, isNotNull);
        await tester.runAsync(() async {
          final codec = await ui.instantiateImageCodec(exportedBytes!);
          final frame = await codec.getNextFrame();
          expect(frame.image.width, frame.image.height);
          frame.image.dispose();
          codec.dispose();
        });
      },
    );

    testWidgets(
      'reset restores zoom/rotation/preset and cancel button returns null',
      (tester) async {
        final pngBytes = await tester.runAsync(
          () => _makeTestPng(width: 120, height: 90),
        );
        String? poppedResult = 'sentinel';

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    poppedResult = await Navigator.of(context).push<String>(
                      MaterialPageRoute<String>(
                        builder: (_) => AppImageCropScreen(
                          sourcePath: 'memory://reset.png',
                          initialBytes: pngBytes,
                        ),
                      ),
                    );
                  },
                  child: const Text('Launch'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Launch'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('crop-rotate-button')));
        await tester.tap(find.byKey(const ValueKey('crop-preset-wide')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('crop-reset-button')));
        await tester.pumpAndSettle();
        expect(find.text('1.0x'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('crop-cancel-button')));
        await tester.pumpAndSettle();

        expect(poppedResult, isNull);
      },
    );
  });
}
