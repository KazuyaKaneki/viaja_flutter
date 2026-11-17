import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viaja_app/core/network/api_client.dart';

void main() {
  group('ApiClient timeouts (C-002)', () {
    test('defaults to 20s request timeout and 60s multipart timeout', () {
      final client = ApiClient();
      expect(client.requestTimeout, const Duration(seconds: 20));
      expect(client.multipartTimeout, const Duration(seconds: 60));
    });

    test('throws ApiException(408) with Indonesian message on GET/POST/PUT/DELETE timeout', () async {
      final client = ApiClient(
        baseUrl: 'http://api.test',
        requestTimeout: const Duration(milliseconds: 20),
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return http.Response('{}', 200);
        }),
      );

      for (final call in [
        () => client.get('/api/ping'),
        () => client.post('/api/ping', body: {'a': 1}),
        () => client.put('/api/ping', body: {'a': 1}),
        () => client.delete('/api/ping'),
      ]) {
        await expectLater(
          call(),
          throwsA(
            isA<ApiException>()
                .having((e) => e.statusCode, 'statusCode', 408)
                .having(
                  (e) => e.message,
                  'message',
                  'Server tidak merespons. Coba lagi.',
                ),
          ),
        );
      }
    });

    test('throws ApiException(408) on postMultipart timeout', () async {
      final client = ApiClient(
        baseUrl: 'http://api.test',
        multipartTimeout: const Duration(milliseconds: 20),
        client: MockClient.streaming((request, bodyStream) async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return http.StreamedResponse(const Stream.empty(), 200);
        }),
      );

      await expectLater(
        client.postMultipart('/api/upload', fields: {'title': 'test'}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 408)
              .having(
                (e) => e.message,
                'message',
                'Server tidak merespons. Coba lagi.',
              ),
        ),
      );
    });
  });
}
