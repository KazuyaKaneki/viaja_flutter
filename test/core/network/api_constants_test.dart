import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/network/api_constants.dart';

void main() {
  group('ApiConstants.resolveBaseUrl', () {
    test('uses API_BASE_URL when provided', () {
      expect(
        ApiConstants.resolveBaseUrl(
          defined: 'http://192.168.1.10:8000',
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        'http://192.168.1.10:8000',
      );
    });

    test('uses emulator host on Android without a define', () {
      expect(
        ApiConstants.resolveBaseUrl(
          defined: '',
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        ApiConstants.emulatorBaseUrl,
      );
    });

    test('uses localhost on web and desktop', () {
      expect(
        ApiConstants.resolveBaseUrl(defined: '', isWeb: true),
        ApiConstants.defaultBaseUrl,
      );
      expect(
        ApiConstants.resolveBaseUrl(
          defined: '',
          isWeb: false,
          platform: TargetPlatform.windows,
        ),
        ApiConstants.defaultBaseUrl,
      );
    });
  });

  group('ApiConstants.releaseConfigError', () {
    test('debug builds never block on the server address', () {
      expect(
        ApiConstants.releaseConfigError(defined: '', isRelease: false),
        isNull,
      );
    });

    test('release builds require an explicit https API_BASE_URL', () {
      expect(
        ApiConstants.releaseConfigError(defined: '', isRelease: true),
        contains('wajib'),
      );
      expect(
        ApiConstants.releaseConfigError(
          defined: 'http://10.0.2.2:8000',
          isRelease: true,
        ),
        contains('https'),
      );
      expect(
        ApiConstants.releaseConfigError(
          defined: 'https://api.viaja.id',
          isRelease: true,
        ),
        isNull,
      );
    });
  });
}
