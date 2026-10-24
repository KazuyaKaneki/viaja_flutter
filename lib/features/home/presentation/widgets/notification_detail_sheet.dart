import 'package:flutter/material.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/home/domain/models/notification_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/notification_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/notification_list_widgets.dart';

class NotificationDetailSheet extends ConsumerWidget {
  final String notificationId;
  final VoidCallback onPrimaryAction;

  const NotificationDetailSheet({
    super.key,
    required this.notificationId,
    required this.onPrimaryAction,
  });

  static Future<void> show(
    BuildContext context, {
    required String notificationId,
    required VoidCallback onPrimaryAction,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => NotificationDetailSheet(
        notificationId: notificationId,
        onPrimaryAction: onPrimaryAction,
      ),
    );
  }

  static String primaryLabelFor(NotificationKind kind) => switch (kind) {
    NotificationKind.destination => 'Lihat di Eksplorasi',
    NotificationKind.event => 'Buka Event',
    NotificationKind.follower => 'Lihat Pengikut',
    NotificationKind.mission => 'Buka Hub Misi',
    NotificationKind.general => 'Tutup',
  };

  static IconData _primaryIconFor(NotificationKind kind) => switch (kind) {
    NotificationKind.destination => Icons.navigation_rounded,
    NotificationKind.event => Icons.emoji_events_rounded,
    NotificationKind.follower => Icons.people_alt_rounded,
    NotificationKind.mission => Icons.flag_rounded,
    NotificationKind.general => Icons.check_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(
      notificationViewModelProvider.select(
        (state) => state.itemById(notificationId),
      ),
    );
    if (item == null) return const SizedBox.shrink();

    final content = switch (item.kind) {
      NotificationKind.destination => _DestinationSummary(item: item),
      NotificationKind.event => _EventSummary(item: item),
      NotificationKind.follower => _FollowerSummary(item: item),
      NotificationKind.mission => _MissionSummary(item: item),
      NotificationKind.general => _GeneralSummary(item: item),
    };

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.slateDivider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _SheetHeading(item: item),
            const SizedBox(height: 16),
            content,
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                key: const ValueKey('notification-sheet-primary'),
                onPressed: onPrimaryAction,
                icon: Icon(
                  _primaryIconFor(item.kind),
                  color: AppColors.cardWhite,
                  size: 20,
                ),
                label: Text(
                  primaryLabelFor(item.kind),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cardWhite,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetHeading extends StatelessWidget {
  final NotificationItem item;

  const _SheetHeading({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NotificationLeadingVisual(item: item, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyDarkText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.timeAgo,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.slateTextMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  const _InfoPill({
    required this.icon,
    required this.label,
    this.color = AppColors.brandBlue,
    this.background = AppColors.brandBluePastel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final Widget child;

  const _SummaryCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: child,
    );
  }
}

class _SummaryImage extends StatelessWidget {
  final String? imagePath;
  final IconData fallbackIcon;

  const _SummaryImage({required this.imagePath, required this.fallbackIcon});

  Widget _fallback() {
    return Container(
      height: 140,
      width: double.infinity,
      color: AppColors.skyBlueBadge,
      alignment: Alignment.center,
      child: Icon(fallbackIcon, size: 44, color: AppColors.buttonBlue),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: path == null
          ? _fallback()
          : Image(
              image: AppImagePath.provider(path) ?? AssetImage(path),
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _fallback(),
            ),
    );
  }
}

class _PlaceTitle extends StatelessWidget {
  final String name;
  final String? location;

  const _PlaceTitle({required this.name, this.location});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.navyDarkText,
          ),
        ),
        if (location != null) ...[
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                size: 14,
                color: AppColors.slateTextMuted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  location!,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.slateTextMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _MessageBody extends StatelessWidget {
  final NotificationItem item;

  const _MessageBody({required this.item});

  @override
  Widget build(BuildContext context) {
    return NotificationMessageText(
      item: item,
      style: GoogleFonts.poppins(
        fontSize: 12,
        height: 1.45,
        color: AppColors.slateTextMedium,
      ),
    );
  }
}

class _DestinationSummary extends StatelessWidget {
  final NotificationItem item;

  const _DestinationSummary({required this.item});

  @override
  Widget build(BuildContext context) {
    final catalog = item.destinationId == null
        ? null
        : DestinationCatalog.byId(item.destinationId!);
    final name = catalog?.name ?? item.placeName ?? item.title;
    final location = catalog?.location ?? item.placeLocation;
    final xp = catalog?.xpReward ?? item.xpReward;

    return _SummaryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SummaryImage(
            imagePath: catalog?.imagePath ?? item.thumbnailPath,
            fallbackIcon: Icons.landscape_rounded,
          ),
          const SizedBox(height: 12),
          _PlaceTitle(name: name, location: location),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (item.distanceLabel != null)
                _InfoPill(
                  icon: Icons.near_me_rounded,
                  label: item.distanceLabel!,
                ),
              if (xp != null)
                _InfoPill(
                  icon: Icons.stars_rounded,
                  label: '+$xp XP',
                  color: AppColors.rewardAmberText,
                  background: AppColors.rewardAmberPastel,
                ),
              if (catalog != null)
                _InfoPill(
                  icon: Icons.star_rounded,
                  label: catalog.rating.toStringAsFixed(1),
                  color: AppColors.rewardAmberText,
                  background: AppColors.rewardAmberPastel,
                ),
              if (item.statLabel != null)
                _InfoPill(
                  icon: Icons.groups_rounded,
                  label: item.statLabel!,
                  color: AppColors.missionPurple,
                  background: AppColors.missionPurplePastel,
                ),
            ],
          ),
          const SizedBox(height: 10),
          _MessageBody(item: item),
        ],
      ),
    );
  }
}

class _EventSummary extends ConsumerWidget {
  final NotificationItem item;

  const _EventSummary({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventState = ref.watch(eventViewModelProvider);
    if (!eventState.hasEvent) return const SizedBox.shrink();
    final babak = eventState.activeBabak;

    return _SummaryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [AppColors.eventNavyStart, AppColors.eventNavyEnd],
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.rewardAmber,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        babak.roundTitle,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                          color: AppColors.infoCyan,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.placeName ?? babak.title,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                      ),
                      Text(
                        babak.periodText,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.cardWhite.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (item.statLabel != null)
                _InfoPill(
                  icon: Icons.timer_rounded,
                  label: 'Sisa ${item.statLabel!}',
                  color: AppColors.socialPinkText,
                  background: AppColors.socialPinkPastel,
                ),
              _InfoPill(
                icon: Icons.groups_rounded,
                label: '${babak.totalParticipants} peserta',
              ),
              _InfoPill(
                icon: Icons.key_rounded,
                label: eventState.userProgressText,
                color: AppColors.rewardAmberText,
                background: AppColors.rewardAmberPastel,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _MessageBody(item: item),
        ],
      ),
    );
  }
}

class _FollowerSummary extends ConsumerWidget {
  final NotificationItem item;

  const _FollowerSummary({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFollowedBack = ref.watch(
      notificationViewModelProvider.select(
        (state) => state.isFollowedBack(item.actorId),
      ),
    );

    return _SummaryCard(
      child: Column(
        children: [
          NotificationActorAvatar(item: item, size: 72),
          const SizedBox(height: 10),
          Text(
            item.actorName ?? '',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.navyDarkText,
            ),
          ),
          if (item.actorHandle != null)
            Text(
              item.actorHandle!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextMuted,
              ),
            ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (item.actorLevel != null)
                _InfoPill(
                  icon: Icons.military_tech_rounded,
                  label: 'Level ${item.actorLevel}',
                ),
              if (item.mutualInfo != null)
                _InfoPill(
                  icon: Icons.people_alt_rounded,
                  label: item.mutualInfo!,
                  color: AppColors.missionPurple,
                  background: AppColors.missionPurplePastel,
                ),
            ],
          ),
          if (item.actorId != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: OutlinedButton.icon(
                key: const ValueKey('notification-follow-back'),
                onPressed: () => ref
                    .read(notificationViewModelProvider.notifier)
                    .toggleFollowBack(item.actorId!),
                icon: Icon(
                  isFollowedBack
                      ? Icons.check_rounded
                      : Icons.person_add_alt_1_rounded,
                  size: 18,
                  color: isFollowedBack
                      ? AppColors.slateTextMuted
                      : AppColors.brandBlue,
                ),
                label: Text(
                  isFollowedBack ? 'Mengikuti' : 'Ikuti Balik',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isFollowedBack
                        ? AppColors.slateTextMuted
                        : AppColors.brandBlue,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: isFollowedBack
                        ? AppColors.slateBorder
                        : AppColors.brandBlue,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MissionSummary extends StatelessWidget {
  final NotificationItem item;

  const _MissionSummary({required this.item});

  Widget _missionThumbnail(String? path) {
    final fallback = Container(
      width: 64,
      height: 64,
      color: AppColors.rewardAmberPastel,
      child: const Icon(Icons.flag_rounded, color: AppColors.rewardAmber),
    );
    if (path == null) return fallback;
    return Image(
      image: AppImagePath.provider(path) ?? AssetImage(path),
      width: 64,
      height: 64,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = item.destinationId == null
        ? null
        : DestinationCatalog.byId(item.destinationId!);
    final mission = catalog?.mission;

    return _SummaryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: _missionThumbnail(
                  catalog?.imagePath ?? item.thumbnailPath,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PlaceTitle(
                  name: catalog?.name ?? item.placeName ?? item.title,
                  location: catalog?.location ?? item.placeLocation,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (item.xpReward != null)
                _InfoPill(
                  icon: Icons.stars_rounded,
                  label: '+${item.xpReward} XP didapatkan',
                  color: AppColors.rewardAmberText,
                  background: AppColors.rewardAmberPastel,
                ),
              const _InfoPill(
                icon: Icons.check_circle_rounded,
                label: 'Check-in selesai',
                color: AppColors.successGreenText,
                background: AppColors.successGreenPastel,
              ),
            ],
          ),
          if (mission != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.pageBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.flag_rounded,
                    size: 18,
                    color: AppColors.missionPurple,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${mission.title} · ${mission.waypointCount} waypoint',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navyDarkText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          _MessageBody(item: item),
        ],
      ),
    );
  }
}

class _GeneralSummary extends StatelessWidget {
  final NotificationItem item;

  const _GeneralSummary({required this.item});

  @override
  Widget build(BuildContext context) {
    return _SummaryCard(child: _MessageBody(item: item));
  }
}
