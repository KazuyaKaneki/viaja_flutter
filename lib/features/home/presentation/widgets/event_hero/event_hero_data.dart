import 'package:flutter/material.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';

class EventHeroStop {
  final String name;
  final String photoAsset;
  final bool isClaimed;
  final bool isNext;

  const EventHeroStop({
    required this.name,
    required this.photoAsset,
    required this.isClaimed,
    required this.isNext,
  });
}

class EventHeroData {
  final String title;
  final String roundLabel;
  final String seriesLabel;
  final String rewardBadgeRarity;
  final String roundCaption;
  final String roundNumber;
  final String tagline;
  final String coverAsset;
  final bool isCompleted;
  final String badgeLabel;
  final String countdownCaption;
  final String countdownValue;
  final int keysCount;
  final int totalKeys;
  final int percentage;
  final String progressText;
  final String rankShort;
  final String rankText;
  final String xpLabel;
  final String rewardBadgeLabel;
  final String actionLabel;
  final IconData actionIcon;
  final bool actionEnabled;

  /// Announced event that has not started: no XP, keys or rank to show yet.
  final bool isAnnouncement;

  /// "N pos · M peserta", shown instead of the key progress.
  final String announcementInfo;

  /// Start time of an announced event, e.g. "Mulai 4 Nov, 08.00".
  final String startLabel;

  /// Short date and time for the ticket stub of an announced event.
  final String startDay;
  final String startTime;
  final List<EventHeroStop> stops;

  const EventHeroData({
    required this.title,
    required this.roundLabel,
    required this.seriesLabel,
    required this.rewardBadgeRarity,
    required this.roundCaption,
    required this.roundNumber,
    required this.tagline,
    required this.coverAsset,
    required this.isCompleted,
    required this.badgeLabel,
    required this.countdownCaption,
    required this.countdownValue,
    required this.keysCount,
    required this.totalKeys,
    required this.percentage,
    required this.progressText,
    required this.rankShort,
    required this.rankText,
    required this.xpLabel,
    required this.rewardBadgeLabel,
    required this.actionLabel,
    required this.actionIcon,
    this.actionEnabled = true,
    this.isAnnouncement = false,
    this.announcementInfo = '',
    this.startLabel = '',
    this.startDay = '',
    this.startTime = '',
    required this.stops,
  });

  /// The XP chip only shows when the event pays XP.
  bool get showXp => !isAnnouncement && xpLabel != '+0 XP';

  /// Rank chip text, or the start time while the event is announced.
  String get metaChipLabel => isAnnouncement ? startLabel : rankShort;

  IconData get metaChipIcon =>
      isAnnouncement ? Icons.schedule_rounded : Icons.emoji_events_rounded;


  factory EventHeroData.fromState(
    EventState state, {
    String? progressOverride,
    String? actionOverride,
  }) {
    final babak = state.activeBabak;
    final join = state.joinStatus;
    final isCompleted = join == EventJoinStatus.ended;
    final sorted = List<EventLocation>.of(state.locations)
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    final nextIndex = isCompleted
        ? -1
        : sorted.indexWhere((loc) => loc.status != EventKeyStatus.claimed);
    final stops = <EventHeroStop>[
      for (var i = 0; i < sorted.length; i++)
        EventHeroStop(
          name: sorted[i].name,
          photoAsset: sorted[i].photoAsset,
          isClaimed: sorted[i].status == EventKeyStatus.claimed,
          isNext: i == nextIndex,
        ),
    ];
    final roundParts = _roundParts(babak.roundTitle);
    final rank = state.currentUserEntry.rank;

    return EventHeroData(
      title: babak.title,
      roundLabel: _titleCase(babak.roundTitle),
      seriesLabel: _titleCase(babak.roundTitle.split('·').first.trim()),
      rewardBadgeRarity: _rarityOf(babak.badgeRewardLabel),
      roundCaption: roundParts.$1,
      roundNumber: roundParts.$2,
      tagline: babak.tagline,
      coverAsset: babak.coverAsset,
      isCompleted: isCompleted,
      badgeLabel: switch (join) {
        EventJoinStatus.ended => 'EVENT SELESAI',
        EventJoinStatus.notStarted => 'SEGERA DIMULAI',
        _ => 'EVENT AKTIF',
      },
      countdownCaption: switch (join) {
        EventJoinStatus.ended => 'STATUS',
        EventJoinStatus.notStarted => 'MULAI DALAM',
        _ => 'SELESAI DALAM',
      },
      countdownValue: join == EventJoinStatus.notStarted
          ? state.untilStartFormatted
          : state.remainingTimeFormatted,
      keysCount: state.userKeysCount,
      totalKeys: stops.isEmpty ? 3 : stops.length,
      percentage: state.userProgressPercentage,
      progressText: progressOverride ?? state.userProgressText,
      rankShort: '#$rank',
      rankText: 'Peringkat #$rank',
      xpLabel: '+${AppNumberFormatter.formatThousands(babak.rewardXp)} XP',
      rewardBadgeLabel: babak.badgeRewardLabel,
      actionLabel: actionOverride ?? _actionLabel(join),
      actionIcon: switch (join) {
        EventJoinStatus.ended => Icons.emoji_events_rounded,
        EventJoinStatus.notStarted => Icons.schedule_rounded,
        EventJoinStatus.canJoin => Icons.flag_rounded,
        EventJoinStatus.joined => Icons.play_arrow_rounded,
      },
      actionEnabled: join != EventJoinStatus.notStarted,
      isAnnouncement: join == EventJoinStatus.notStarted,
      announcementInfo:
          '${state.totalDestinations} pos · ${babak.totalParticipants} peserta',
      startLabel:
          'Mulai ${_day(state.eventStartsAt)}, ${_time(state.eventStartsAt)}',
      startDay: _day(state.eventStartsAt),
      startTime: _time(state.eventStartsAt),
      stops: stops,
    );
  }

  static const List<String> _months = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Ags',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String _day(DateTime at) => '${at.day} ${_months[at.month]}';

  static String _time(DateTime at) =>
      '${at.hour.toString().padLeft(2, '0')}.${at.minute.toString().padLeft(2, '0')}';

  static String _actionLabel(EventJoinStatus status) => switch (status) {
    EventJoinStatus.notStarted => 'Segera dimulai',
    EventJoinStatus.canJoin => 'Ikuti Event',
    EventJoinStatus.joined => 'Lanjutkan Event',
    EventJoinStatus.ended => 'Lihat Hasil',
  };

  static String _rarityOf(String label) {
    final parts = label.split('·');
    final rarity = parts.length > 1 ? parts.last.trim() : '';
    return rarity.isEmpty ? 'Lencana' : rarity;
  }

  static String _titleCase(String value) {
    return value
        .toLowerCase()
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  static (String, String) _roundParts(String roundTitle) {
    final segment = roundTitle.split('·').last.trim();
    final words = segment.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.length >= 2) {
      return (words.sublist(0, words.length - 1).join(' '), words.last);
    }
    return ('BABAK', segment);
  }
}
