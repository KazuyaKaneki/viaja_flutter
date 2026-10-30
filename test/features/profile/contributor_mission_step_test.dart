import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

void main() {
  test('A photo step sends its subject and reference photos', () {
    const step = ContributorMissionStep(
      title: 'Basecamp',
      latitude: -7.39,
      longitude: 110.37,
      isPhotoCheck: true,
      photoSubject: '  Gapura Basecamp Sawit ',
      photoReferenceUrls: ['/storage/contributor-uploads/a.jpg'],
    );

    final json = step.toJson();

    expect(json['verification'], 'photo');
    expect(json['photo_subject'], 'Gapura Basecamp Sawit');
    expect(json['photo_reference_urls'], [
      '/storage/contributor-uploads/a.jpg',
    ]);
  });

  test('A GPS step sends no photo fields', () {
    const step = ContributorMissionStep(
      title: 'Gerbang',
      latitude: -7.6,
      longitude: 110.2,
      photoSubject: 'leftover',
    );

    final json = step.toJson();

    expect(json['verification'], 'gps');
    expect(json.containsKey('photo_subject'), isFalse);
    expect(json.containsKey('photo_reference_urls'), isFalse);
  });

  test('A photo step from the server keeps its subject and photos', () {
    final step = ContributorMissionStep.fromJson({
      'title': 'Loket',
      'latitude': -7.2,
      'longitude': 109.9,
      'type': 'photo_check',
      'photo_subject': 'Papan loket',
      'photo_reference_urls': ['/storage/x.jpg'],
    });

    expect(step.isPhotoCheck, isTrue);
    expect(step.photoSubject, 'Papan loket');
    expect(step.photoReferenceUrls, ['/storage/x.jpg']);
  });
}
