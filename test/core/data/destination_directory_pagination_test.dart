import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/network/api_client.dart';

void main() {
  test(
    'an empty server directory clears previously loaded destinations',
    () async {
      var requestCount = 0;
      final client = ApiClient(
        baseUrl: 'http://api.test',
        client: MockClient((request) async {
          requestCount++;
          final data = requestCount == 1
              ? [
                  {
                    'id': 7,
                    'name': 'Server Destination',
                    'slug': 'server-destination',
                    'latitude': -7.5,
                    'longitude': 110.2,
                  },
                ]
              : <Map<String, dynamic>>[];
          return http.Response(
            jsonEncode({'data': data, 'current_page': 1, 'last_page': 1}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      final container = ProviderContainer(
        overrides: [apiClientProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(destinationDirectoryProvider.notifier);
      expect(await notifier.refresh(), isTrue);
      expect(container.read(destinationDirectoryProvider).isEmpty, isFalse);

      expect(await notifier.refresh(), isTrue);
      expect(container.read(destinationDirectoryProvider).isEmpty, isTrue);
      expect(requestCount, 2);
    },
  );
}
