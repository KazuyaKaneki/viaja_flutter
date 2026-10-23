import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/features/home/presentation/view_models/scan_qr_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/scan_qr_view.dart';

import 'package:viaja_app/features/exploration/domain/models/check_in_result.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';

import '../../helpers/fake_check_in_gateway.dart';
import 'fakes/fake_scan_qr_scanner.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<ProviderContainer> pumpScanQr(
    WidgetTester tester,
    FakeScanQrScanner scanner, {
    ScanQrImageReader? imageReader,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: scanQrTestOverrides(scanner, imageReader: imageReader),
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ScanQrView()),
      ),
    );
    await tester.pump();
    await tester.pump();
    return container;
  }

  group('MockScanQrRepository', () {
    const repository = MockScanQrRepository();

    test('accepts known plakat codes and 4-6 alphanumeric codes', () {
      final plakat = repository.validate('viaja-borobudur');
      expect(plakat.isValid, true);
      expect(plakat.posName, 'QR Plakat Candi Borobudur');

      final manual = repository.validate('pos123');
      expect(manual.isValid, true);
      expect(manual.posName, 'Kode Pos: POS123');
    });

    test('rejects unrelated QR content', () {
      expect(repository.validate('https://example.com').isValid, false);
      expect(repository.validate('AB').isValid, false);
      expect(repository.validate('ABCDEFG').isValid, false);
    });
  });

  group('ScanQrViewModel', () {
    test('a destination plakat checks in through the server once', () async {
      final gateway = FakeCheckInGateway(xp: 120);
      final container = ProviderContainer(
        overrides: [checkInGatewayProvider.overrideWithValue(gateway)],
      );
      addTearDown(container.dispose);
      final sub = container.listen(scanQrViewModelProvider, (_, _) {});
      addTearDown(sub.close);
      final viewModel = container.read(scanQrViewModelProvider.notifier);
      final startXp = container.read(userProgressProvider).weeklyXp;

      viewModel.onCodeDetected('VIAJA-BOROBUDUR');
      expect(container.read(scanQrViewModelProvider).isScanningPaused, true);
      viewModel.onCodeDetected('POS999');
      expect(
        container.read(scanQrViewModelProvider).detectedCode,
        'VIAJA-BOROBUDUR',
      );

      final result = await viewModel.verifyDetectedCode();
      expect(result?.isValid, true);
      expect(result?.xpAwarded, 120);
      expect(gateway.submitted.single.id, 'candi-borobudur');
      expect(gateway.methods.single, CheckInMethod.qr);
      expect(gateway.codes.single, 'VIAJA-BOROBUDUR');
      expect(
        container.read(scanQrViewModelProvider).status,
        ScanQrStatus.success,
      );
      expect(container.read(userProgressProvider).weeklyXp, startXp + 120);

      viewModel.rescan();
      viewModel.onCodeDetected('VIAJA-BOROBUDUR');
      final again = await viewModel.verifyDetectedCode();
      expect(again?.isValid, false);
      expect(
        container.read(scanQrViewModelProvider).errorMessage,
        'Kode ini sudah diklaim',
      );
      expect(gateway.submitted, hasLength(1));
      expect(container.read(userProgressProvider).weeklyXp, startXp + 120);
    });

    test('mission and event codes give no XP here', () async {
      final gateway = FakeCheckInGateway();
      final container = ProviderContainer(
        overrides: [checkInGatewayProvider.overrideWithValue(gateway)],
      );
      addTearDown(container.dispose);
      final sub = container.listen(scanQrViewModelProvider, (_, _) {});
      addTearDown(sub.close);
      final viewModel = container.read(scanQrViewModelProvider.notifier);
      final startXp = container.read(userProgressProvider).weeklyXp;

      viewModel.onCodeDetected('VIAJA-RELIEF01');
      final artifact = await viewModel.verifyDetectedCode();
      expect(artifact?.isValid, false);
      expect(artifact?.message, ScanQrViewModel.missionArtifactMessage);

      viewModel.rescan();
      final manual = await viewModel.submitManualCode('POS123');
      expect(manual?.isValid, false);
      expect(manual?.message, ScanQrViewModel.eventPostMessage);

      expect(gateway.submitted, isEmpty);
      expect(container.read(userProgressProvider).weeklyXp, startXp);
    });

    test('a refused check-in shows the server message', () async {
      final container = ProviderContainer(
        overrides: [
          checkInGatewayProvider.overrideWithValue(
            FakeCheckInGateway(failure: 'Kamu 900 m dari titik check-in'),
          ),
        ],
      );
      addTearDown(container.dispose);
      final sub = container.listen(scanQrViewModelProvider, (_, _) {});
      addTearDown(sub.close);
      final viewModel = container.read(scanQrViewModelProvider.notifier);

      viewModel.onCodeDetected('VIAJA-BOROBUDUR');
      final result = await viewModel.verifyDetectedCode();

      expect(result?.isValid, false);
      expect(
        container.read(scanQrViewModelProvider).errorMessage,
        'Kamu 900 m dari titik check-in',
      );
      expect(
        container.read(scanQrViewModelProvider).status,
        ScanQrStatus.invalid,
      );
    });

    test('manual code validation follows the 4-6 character rule', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sub = container.listen(scanQrViewModelProvider, (_, _) {});
      addTearDown(sub.close);
      final viewModel = container.read(scanQrViewModelProvider.notifier);

      expect(
        viewModel.validateManualCode('AB'),
        'Masukkan minimal 4 - 6 digit kode',
      );
      expect(
        viewModel.validateManualCode('AB-1'),
        'Kode hanya boleh berisi huruf dan angka',
      );
      expect(viewModel.validateManualCode('POS150'), isNull);
    });
  });

  testWidgets('renders story-style scan layout', (tester) async {
    await pumpScanQr(tester, FakeScanQrScanner());

    expect(find.text('Scan QR'), findsOneWidget);
    expect(find.text('QR · Plakat'), findsOneWidget);
    expect(find.text('Pindai Plakat'), findsOneWidget);
    expect(find.text('Menunggu kode...'), findsOneWidget);
    expect(find.text('Galeri'), findsOneWidget);
    expect(find.text('Kode Manual'), findsOneWidget);
    expect(find.text('Masukkan Kode Manual'), findsOneWidget);
    expect(
      find.text('Pindai plakat destinasi untuk check-in dan XP'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    expect(find.byIcon(Icons.flip_camera_ios_rounded), findsOneWidget);
  });

  testWidgets('flash toggle switches icon when camera is ready', (
    tester,
  ) async {
    final scanner = FakeScanQrScanner();
    await pumpScanQr(tester, scanner);

    await tester.tap(find.byIcon(Icons.flash_off_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.flash_on_rounded), findsOneWidget);
    expect(scanner.config!.isTorchOn, true);
  });

  testWidgets('detected plakat checks in and shows the server XP', (
    tester,
  ) async {
    final scanner = FakeScanQrScanner();
    final container = await pumpScanQr(tester, scanner);
    final startXp = container.read(userProgressProvider).weeklyXp;

    scanner.emit('VIAJA-BOROBUDUR');
    await tester.pump();

    expect(find.text('Kode terdeteksi'), findsOneWidget);
    expect(find.text('VIAJA-BOROBUDUR'), findsOneWidget);
    expect(scanner.config!.isPaused, true);

    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();

    expect(find.text('Check-in Pos Berhasil!'), findsOneWidget);
    expect(find.text('QR Plakat Candi Borobudur'), findsOneWidget);
    // FakeCheckInGateway awards 50 XP.
    expect(find.text('+50 XP'), findsWidgets);
    expect(container.read(userProgressProvider).weeklyXp, startXp + 50);
  });

  testWidgets('invalid QR shows invalid status and allows rescanning', (
    tester,
  ) async {
    final scanner = FakeScanQrScanner();
    final container = await pumpScanQr(tester, scanner);
    final startXp = container.read(userProgressProvider).weeklyXp;

    scanner.emit('https://example.com/promo');
    await tester.pump();
    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();

    expect(find.text('Tidak valid'), findsOneWidget);
    expect(find.text('Kode bukan plakat Viaja'), findsOneWidget);
    expect(find.text('Check-in Pos Berhasil!'), findsNothing);
    expect(container.read(userProgressProvider).weeklyXp, startXp);

    await tester.tap(find.text('Pindai Ulang'));
    await tester.pump();
    expect(find.text('Menunggu kode...'), findsOneWidget);
    expect(scanner.config!.isPaused, false);
  });

  testWidgets('manual event code is sent to the Event page', (tester) async {
    final container = await pumpScanQr(tester, FakeScanQrScanner());
    final startXp = container.read(userProgressProvider).weeklyXp;

    await tester.tap(find.text('Kode Manual'));
    await tester.pumpAndSettle();
    expect(find.text('Validasi & Check-in'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'AB');
    await tester.tap(find.text('Validasi & Check-in'));
    await tester.pump();
    expect(find.text('Masukkan minimal 4 - 6 digit kode'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'POS123');
    await tester.tap(find.text('Validasi & Check-in'));
    await tester.pumpAndSettle();

    expect(find.text('Check-in Pos Berhasil!'), findsNothing);
    expect(find.text(ScanQrViewModel.eventPostMessage), findsOneWidget);
    expect(container.read(userProgressProvider).weeklyXp, startXp);
  });

  testWidgets('permission denied shows fallback with retry and manual code', (
    tester,
  ) async {
    final scanner = FakeScanQrScanner(
      initialStatus: ScanCameraStatus.permissionDenied,
    );
    await pumpScanQr(tester, scanner);

    expect(find.text('Izin kamera ditolak'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(find.text('Kode · Manual'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pump();
    await tester.pump();
    expect(scanner.retryTokens, [0, 1]);
    expect(find.text('Izin kamera ditolak'), findsOneWidget);

    await tester.tap(find.text('Masukkan Kode Manual'));
    await tester.pumpAndSettle();
    expect(find.text('Validasi & Check-in'), findsOneWidget);
  });

  testWidgets('missing camera shows unavailable fallback', (tester) async {
    await pumpScanQr(
      tester,
      FakeScanQrScanner(initialStatus: ScanCameraStatus.unavailable),
    );

    expect(find.text('Kamera tidak tersedia'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });

  testWidgets('gallery QR result moves to detected state', (tester) async {
    await pumpScanQr(
      tester,
      FakeScanQrScanner(),
      imageReader: const FakeScanQrImageReader(
        GalleryScanResult(GalleryScanOutcome.found, code: 'VIAJA-RELIEF01'),
      ),
    );

    await tester.tap(find.text('Galeri'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Kode terdeteksi'), findsOneWidget);
    expect(find.text('VIAJA-RELIEF01'), findsOneWidget);
  });
}
