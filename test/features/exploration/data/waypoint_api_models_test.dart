import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/data/models/waypoint_api_models.dart';

void main() {
  test(
    'parses Laravel target identification object without stringifying it',
    () {
      final response = WaypointCurrentResponse.fromJson({
        'message': 'Success',
        'data': {
          'mission': {'total_steps': 1},
          'current_step': {
            'id': 42,
            'step_number': 1,
            'title': 'Gerbang Utama',
            'target_identification': {
              'title': 'Plakat gerbang',
              'hint': 'Di sisi timur pintu masuk',
            },
          },
        },
      });

      expect(response.currentStep?.targetIdentification, 'Plakat gerbang');
      expect(
        response.currentStep?.targetIdentificationHint,
        'Di sisi timur pintu masuk',
      );
      expect(response.toDomainTask().targetTitle, 'Plakat gerbang');
      expect(
        response.toDomainTask().targetSubtitle,
        'Di sisi timur pintu masuk',
      );
      expect(response.currentStep?.toJson()['target_identification'], {
        'title': 'Plakat gerbang',
        'hint': 'Di sisi timur pintu masuk',
      });
    },
  );
}
