import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';

class PostXpQuota {
  final int? remainingToday;
  final int? xpAmount;

  const PostXpQuota({this.remainingToday, this.xpAmount});

  bool get hasBonusAvailable => remainingToday != null && remainingToday! > 0;

  int get effectiveXpAmount =>
      (xpAmount != null && xpAmount! > 0) ? xpAmount! : 150;
}

final feedPostXpQuotaProvider = FutureProvider.autoDispose<PostXpQuota>((
  ref,
) async {
  final session = ref.watch(sessionProvider).value;
  if (session == null || !session.isLoggedIn || !session.hasAccessToken) {
    return const PostXpQuota();
  }
  try {
    final quota = await ref
        .read(feedsRemoteRepositoryProvider)
        .fetchPostXpQuota();
    return PostXpQuota(
      remainingToday: quota.remainingToday,
      xpAmount: quota.xpAmount,
    );
  } catch (_) {
    return const PostXpQuota();
  }
});
