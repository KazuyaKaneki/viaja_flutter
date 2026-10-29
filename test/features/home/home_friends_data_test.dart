import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/avatar_paths.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_data.dart';

FeedPost _post(String id, String authorId) => FeedPost(
  id: id,
  authorId: authorId,
  author: 'Penulis $authorId',
  handle: '@$authorId',
  location: 'Indonesia',
  avatarPath: AvatarPaths.neutral,
  title: 'Judul $id',
  caption: '',
  likesCount: 0,
  commentsCount: 0,
  timeAgo: '1j',
);

FeedStory _story(String userId) => FeedStory(
  id: 'story-$userId',
  userId: userId,
  name: 'Teman $userId',
  avatarPath: AvatarPaths.neutral,
  items: const [],
);

void main() {
  group('HomeFriendsData', () {
    test('has no stories and no postcard without friends', () {
      final data = HomeFriendsData.from(const FeedsState());

      expect(data.hasStories, isFalse);
      expect(data.postcard, isNull);
    });

    test('never lists your own story or your own post', () {
      final data = HomeFriendsData.from(
        FeedsState(
          stories: [_story('kamu'), _story('7')],
          posts: [_post('p-own', 'kamu')],
          followedTravelerIds: const {'kamu'},
        ),
      );

      expect(data.stories.map((s) => s.userId), ['7']);
      expect(data.postcard, isNull);
    });

    test('a post from someone you do not follow is not a postcard', () {
      final data = HomeFriendsData.from(FeedsState(posts: [_post('p-1', '9')]));

      expect(data.postcard, isNull);
    });

    test('the postcard comes from a followed traveler', () {
      final data = HomeFriendsData.from(
        FeedsState(
          posts: [_post('p-own', 'kamu'), _post('p-1', '9')],
          followedTravelerIds: const {'9'},
        ),
      );

      expect(data.postcard?.id, 'p-1');
    });

    test('a blocked traveler is left out', () {
      final data = HomeFriendsData.from(
        FeedsState(
          stories: [_story('9')],
          posts: [_post('p-1', '9')],
          followedTravelerIds: const {'9'},
          blockedUserIds: const {'9'},
        ),
      );

      expect(data.hasStories, isFalse);
      expect(data.postcard, isNull);
    });
  });

  group('AvatarPaths', () {
    test('an account without a saved photo gets the neutral avatar', () {
      expect(AvatarPaths.of(null), AvatarPaths.neutral);
      expect(AvatarPaths.of('  '), AvatarPaths.neutral);
    });

    test('bundled photos of a person are never used as a default', () {
      expect(
        AvatarPaths.of('assets/images/profiluser.png'),
        AvatarPaths.neutral,
      );
      expect(
        AvatarPaths.of('assets/images/feeds/avatar_user.png'),
        AvatarPaths.neutral,
      );
    });

    test('a saved photo is kept', () {
      const url = 'http://127.0.0.1:8000/storage/avatars/a.jpg';

      expect(AvatarPaths.of(url), url);
    });
  });
}
