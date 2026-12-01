enum EventStatus { active, completed }

/// What the event button offers. Joining is only possible while the event
/// runs, and only joined players can claim keys.
enum EventJoinStatus { notStarted, canJoin, joined, ended }

enum EventParticipantRole { winner, keyHolder, participant, nonParticipant }

class EventBonusClaimResult {
  final bool isSuccess;
  final String message;
  final int xpAwarded;
  final EventParticipantRole role;

  const EventBonusClaimResult({
    required this.isSuccess,
    required this.message,
    this.xpAwarded = 0,
    required this.role,
  });
}

class EventPrizeInfo {
  final String title;
  final String subtitle;
  final String badgeText;
  final String countText;
  final String? imageAsset;

  const EventPrizeInfo({
    required this.title,
    required this.subtitle,
    this.badgeText = '',
    this.countText = '',
    this.imageAsset,
  });
}

class EventKetentuanItem {
  final int number;
  final String title;
  final String description;
  final String? highlightText;

  const EventKetentuanItem({
    required this.number,
    required this.title,
    required this.description,
    this.highlightText,
  });
}

class EventBabak {
  final String roundTitle;
  final String title;
  final String subtitle;
  final String periodText;
  final int totalParticipants;
  final EventPrizeInfo grandPrize;
  final List<EventKetentuanItem> terms;
  final EventStatus status;
  final String? officialWinnerName;
  final bool bonusClaimed;
  final int winnerBonusXp;
  final int keyHolderBonusXp;
  final int participantBonusXp;
  final String coverAsset;
  final int rewardXp;
  final String tagline;
  final String badgeRewardLabel;

  const EventBabak({
    required this.roundTitle,
    required this.title,
    required this.subtitle,
    required this.periodText,
    this.totalParticipants = 0,
    required this.grandPrize,
    this.terms = const [],
    this.status = EventStatus.active,
    this.officialWinnerName,
    this.bonusClaimed = false,
    this.winnerBonusXp = 0,
    this.keyHolderBonusXp = 0,
    this.participantBonusXp = 0,
    this.coverAsset = '',
    this.rewardXp = 0,
    this.tagline = '',
    this.badgeRewardLabel = '',
  });

  const EventBabak.empty()
    : roundTitle = '',
      title = '',
      subtitle = '',
      periodText = '',
      totalParticipants = 0,
      grandPrize = const EventPrizeInfo(title: '', subtitle: ''),
      terms = const [],
      status = EventStatus.completed,
      officialWinnerName = null,
      bonusClaimed = false,
      winnerBonusXp = 0,
      keyHolderBonusXp = 0,
      participantBonusXp = 0,
      coverAsset = '',
      rewardXp = 0,
      tagline = '',
      badgeRewardLabel = '';

  EventBabak copyWith({
    String? roundTitle,
    String? title,
    String? subtitle,
    String? periodText,
    int? totalParticipants,
    EventPrizeInfo? grandPrize,
    List<EventKetentuanItem>? terms,
    EventStatus? status,
    String? officialWinnerName,
    bool? bonusClaimed,
    int? winnerBonusXp,
    int? keyHolderBonusXp,
    int? participantBonusXp,
    String? coverAsset,
    int? rewardXp,
    String? tagline,
    String? badgeRewardLabel,
  }) {
    return EventBabak(
      roundTitle: roundTitle ?? this.roundTitle,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      periodText: periodText ?? this.periodText,
      totalParticipants: totalParticipants ?? this.totalParticipants,
      grandPrize: grandPrize ?? this.grandPrize,
      terms: terms ?? this.terms,
      status: status ?? this.status,
      officialWinnerName: officialWinnerName ?? this.officialWinnerName,
      bonusClaimed: bonusClaimed ?? this.bonusClaimed,
      winnerBonusXp: winnerBonusXp ?? this.winnerBonusXp,
      keyHolderBonusXp: keyHolderBonusXp ?? this.keyHolderBonusXp,
      participantBonusXp: participantBonusXp ?? this.participantBonusXp,
      coverAsset: coverAsset ?? this.coverAsset,
      rewardXp: rewardXp ?? this.rewardXp,
      tagline: tagline ?? this.tagline,
      badgeRewardLabel: badgeRewardLabel ?? this.badgeRewardLabel,
    );
  }
}
