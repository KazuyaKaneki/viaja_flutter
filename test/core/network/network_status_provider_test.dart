import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/network_status_provider.dart';

void main() {
  group('networkStatusProvider & ApiClient integration (B-007 / D25)', () {
    test('defaults to online (true) and flips offline on SocketException/ClientException/timeout, back online on 200', () async {
      var mode = 'socket';
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWith((ref) {
            return ApiClient(
              baseUrl: 'http://api.test',
              requestTimeout: const Duration(milliseconds: 20),
              client: MockClient((_) async {
                switch (mode) {
                  case 'socket':
                    throw const SocketException('No route to host');
                  case 'client':
                    throw http.ClientException('Connection closed');
                  case 'timeout':
                    await Future<void>.delayed(
                      const Duration(milliseconds: 100),
                    );
                    return http.Response('{}', 200);
                  default:
                    return http.Response('{"ok":true}', 200);
                }
              }),
              onNetworkStatusChanged: (isOnline) {
                if (ref.mounted) {
                  ref.read(networkStatusProvider.notifier).setOnline(isOnline);
                }
              },
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(networkStatusProvider), isTrue);

      final client = container.read(apiClientProvider);

      // SocketException -> offline
      await expectLater(
        client.get('/api/ping'),
        throwsA(isA<SocketException>()),
      );
      expect(container.read(networkStatusProvider), isFalse);

      // HTTP 200 -> back online
      mode = 'ok';
      await client.get('/api/ping');
      expect(container.read(networkStatusProvider), isTrue);

      // ClientException -> offline
      mode = 'client';
      await expectLater(
        client.get('/api/ping'),
        throwsA(isA<http.ClientException>()),
      );
      expect(container.read(networkStatusProvider), isFalse);

      // HTTP 200 -> back online
      mode = 'ok';
      await client.get('/api/ping');
      expect(container.read(networkStatusProvider), isTrue);

      // TimeoutException -> offline
      mode = 'timeout';
      await expectLater(
        client.get('/api/ping'),
        throwsA(isA<ApiException>()),
      );
      expect(container.read(networkStatusProvider), isFalse);
    });
  });
}
