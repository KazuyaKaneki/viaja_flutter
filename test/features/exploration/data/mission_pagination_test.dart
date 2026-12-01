import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/data/services/exploration_api_service.dart';

void main() {
  test(
    'findMissionIdsForDestination includes missions from later pages',
    () async {
      final requests = <http.Request>[];
      final service = ExplorationApiService(
        ApiClient(
          baseUrl: 'http://api.test',
          client: MockClient((request) async {
            requests.add(request);
            final page = int.parse(request.url.queryParameters['page']!);
            return http.Response(
              jsonEncode({
                'data': [
                  {'id': page * 10 + 1},
                ],
                'current_page': page,
                'last_page': 2,
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      );

      expect(await service.findMissionIdsForDestination(91), [11, 21]);
      expect(requests, hasLength(2));
      for (final request in requests) {
        expect(request.url.path, '/api/missions');
        expect(request.url.queryParameters['destination_id'], '91');
      }
    },
  );
}
