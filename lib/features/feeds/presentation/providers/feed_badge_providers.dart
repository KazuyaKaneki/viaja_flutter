import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

FeedBadgeRarity feedBadgeRarityForXp(int xpReward) {
  if (xpReward >= 1000) return FeedBadgeRarity.legendary;
  if (xpReward >= 500) return FeedBadgeRarity.epic;
  if (xpReward >= 350) return FeedBadgeRarity.rare;
  return FeedBadgeRarity.common;
}

FeedBadgeAttachment feedBadgeFromProfileBadge(ProfileBadge badge) {
  final total = badge.requirements.length;
  final completed = badge.requirements.where((r) => r.isCompleted).length;
  return FeedBadgeAttachment(
    id: badge.id,
    name: badge.name,
    subtitle: badge.subtitle,
    rarity: feedBadgeRarityForXp(badge.xpReward),
    progressLabel: total == 0 ? '1/1' : '$completed/$total',
    iconKey: badge.iconKey,
    location: badge.location,
  );
}

final feedEarnedBadgesProvider = Provider<List<FeedBadgeAttachment>>((ref) {
  final badges = ref.watch(
    profileViewModelProvider.select((state) => state.badges),
  );
  return badges
      .where((badge) => badge.isUnlocked)
      .map(feedBadgeFromProfileBadge)
      .toList(growable: false);
});
