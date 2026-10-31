import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/profile/data/repositories/profile_repository.dart';

void main() {
  group('ProfileRepository Tests', () {
    test('initializes with default ArkansasPP user profile', () {
      final repo = ProfileRepository();
      final profile = repo.getUserProfile();

      expect(profile.name, 'ArkansasPP');
      expect(profile.username, 'arkangaming123');
      expect(profile.level, 14);
      expect(profile.destinationsCount, 42);
      expect(profile.followersCount, 1800);
      expect(profile.photosCount, 20);
      expect(profile.avatarPath, 'assets/images/avatar_default.png');
      expect(profile.coverPath, 'assets/images/backgrounduser.png');
    });

    test('updates user profile correctly', () async {
      final repo = ProfileRepository();
      final initial = repo.getUserProfile();
      final updated = initial.copyWith(name: 'Arkansas New Name');

      final success = await repo.updateUserProfile(updated);
      expect(success, isTrue);
      expect(repo.getUserProfile().name, 'Arkansas New Name');
    });

    test('validates and changes password', () async {
      final repo = ProfileRepository();

      final failWrongCurrent = await repo.changePassword(
        'WrongOldPassword',
        'NewValidPass123!',
      );
      expect(failWrongCurrent, isFalse);

      final failTooShort = await repo.changePassword('ViajaDemo123', 'short');
      expect(failTooShort, isFalse);

      final success = await repo.changePassword(
        'ViajaDemo123',
        r'ViajaBaru123$#$#',
      );
      expect(success, isTrue);
    });

    test('toggles follower relationship and increments/decrements count', () {
      final repo = ProfileRepository();
      final initialFollowingCount = repo.getUserProfile().followingCount;

      repo.toggleFollow('user-reza');
      expect(repo.getUserProfile().followingCount, initialFollowingCount + 1);

      repo.toggleFollow('user-reza');
      expect(repo.getUserProfile().followingCount, initialFollowingCount);
    });

    test('deletes photo from gallery and decrements photosCount', () {
      final repo = ProfileRepository();
      final initialCount = repo.getPhotos().length;
      final initialProfileCount = repo.getUserProfile().photosCount;

      repo.deletePhoto('photo-2');
      expect(repo.getPhotos().length, initialCount - 1);
      expect(repo.getUserProfile().photosCount, initialProfileCount - 1);
      expect(repo.getPhotos().any((p) => p.id == 'photo-2'), isFalse);
    });

    test('ensures only 1 Borobudur photo exists in photos gallery', () {
      final repo = ProfileRepository();
      final borobudurPhotos = repo
          .getPhotos()
          .where((p) => p.title.contains('Borobudur'))
          .toList();
      expect(borobudurPhotos.length, 1);
      expect(borobudurPhotos.first.title, 'Borobudur Sunrise');
    });

    test('contains user added assets and at least 5 photos per category', () {
      final repo = ProfileRepository();
      final photos = repo.getPhotos();

      expect(
        photos.any((p) => p.imagePath == 'assets/images/kotatuasemarang.jpg' || p.imagePath.contains('kota-lama')),
        isTrue,
      );
      expect(
        photos.any((p) => p.imagePath == 'assets/images/curuglawe.jpg' || p.imagePath.contains('curug-lawe')),
        isTrue,
      );

      final gunungPhotos = photos
          .where((p) => p.categoryTag == 'Gunung & Alam')
          .toList();
      final budayaPhotos = photos
          .where((p) => p.categoryTag == 'Wisata Budaya')
          .toList();
      final bahariPhotos = photos
          .where((p) => p.categoryTag == 'Bahari')
          .toList();
      final kulinerPhotos = photos
          .where((p) => p.categoryTag == 'Kuliner')
          .toList();

      expect(gunungPhotos.length, greaterThanOrEqualTo(5));
      expect(budayaPhotos.length, greaterThanOrEqualTo(5));
      expect(bahariPhotos.length, greaterThanOrEqualTo(5));
      expect(kulinerPhotos.length, greaterThanOrEqualTo(5));
    });
  });
}
