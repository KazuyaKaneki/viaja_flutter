import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/domain/models/home_arrival.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/scan_qr_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

Future<void> startHomeCheckIn(BuildContext context, WidgetRef ref) async {
  final checkedIn = await Navigator.of(context)
      .push<bool>(MaterialPageRoute(builder: (_) => const ScanQrView()));
  if (checkedIn != true || !context.mounted) return;
  // Only the destination of this card counts (the plakat may be another one).
  final arrival = ref.read(homeArrivalViewModelProvider);
  if (ref.read(isDestinationCheckedInProvider(arrival.destinationId))) {
    ref.read(homeArrivalViewModelProvider.notifier).markCheckedIn();
  }
}

class HomeCheckInCard extends ConsumerWidget {
  const HomeCheckInCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arrival = ref.watch(homeArrivalViewModelProvider);
    if (arrival.destinationId.isEmpty) {
      return const SizedBox.shrink();
    }
    if (!arrival.isAtDestination) {
      return HomeNavigatingCard(
        destinationName: arrival.destinationName,
        distanceLabel: arrival.distanceLabel,
        photoAsset: arrival.photoAsset,
        travelLabel: arrival.travelLabel,
        openUntilLabel: arrival.openUntilLabel,
        xpReward: arrival.xpReward,
        onNavigate: () {
          ref
              .read(explorationFocusDestinationProvider.notifier)
              .focus(arrival.destinationId);
          ref.read(homeViewModelProvider.notifier).setNavIndex(1);
        },
      );
    }
    final nextStreak = ref.watch(
      streakViewModelProvider.select((s) => s.currentStreak + 1),
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      child: arrival.isCheckedIn
          ? _CompletedCheckIn(
              key: const ValueKey('home-check-in-done'),
              arrival: arrival,
            )
          : _PendingCheckIn(
              key: const ValueKey('home-check-in-card'),
              arrival: arrival,
              nextStreak: nextStreak,
              onCheckIn: () => startHomeCheckIn(context, ref),
            ),
    );
  }
}

class HomeNavigatingCard extends StatelessWidget {
  final String destinationName;
  final String distanceLabel;
  final String photoAsset;
  final String travelLabel;
  final String openUntilLabel;
  final int xpReward;
  final VoidCallback onNavigate;

  const HomeNavigatingCard({
    super.key,
    required this.destinationName,
    required this.distanceLabel,
    required this.photoAsset,
    required this.travelLabel,
    required this.openUntilLabel,
    required this.xpReward,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    const chipPadding = EdgeInsets.symmetric(horizontal: 6, vertical: 2);
    return _CheckInShell(
      key: const ValueKey('home-navigating-card'),
      accent: AppColors.brandBlue,
      child: Row(
        children: [
          _ArrivalThumb(asset: photoAsset, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const ViajaChip(
                  label: 'Terdekat darimu',
                  icon: Icons.near_me_rounded,
                  backgroundColor: AppColors.brandBluePastel,
                  textColor: AppColors.brandBlueDark,
                  fontSize: 9,
                  padding: chipPadding,
                ),
                const SizedBox(height: 4),
                Text(
                  '$destinationName hanya $distanceLabel darimu',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextDark,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    ViajaChip(
                      label: travelLabel,
                      icon: travelLabel.startsWith('Berkendara')
                          ? Icons.directions_car_rounded
                          : Icons.directions_walk_rounded,
                      backgroundColor: AppColors.slateDivider,
                      textColor: AppColors.slateTextMuted,
                      fontSize: 9,
                      padding: chipPadding,
                    ),
                    ViajaChip(
                      label: openUntilLabel,
                      icon: Icons.access_time_rounded,
                      backgroundColor: AppColors.slateDivider,
                      textColor: AppColors.slateTextMuted,
                      fontSize: 9,
                      padding: chipPadding,
                    ),
                    ViajaChip(
                      label: '+$xpReward XP',
                      icon: Icons.flash_on_rounded,
                      backgroundColor: AppColors.rewardAmberPastel,
                      textColor: AppColors.rewardAmberText,
                      fontSize: 9,
                      padding: chipPadding,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            key: const ValueKey('home-navigating-button'),
            onPressed: onNavigate,
            icon: const Icon(Icons.navigation_rounded, size: 14),
            label: Text(
              'Navigasi',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.brandBlueDark,
              backgroundColor: AppColors.brandBluePastel,
              side: const BorderSide(color: AppColors.brandBlue),
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              tapTargetSize: MaterialTapTargetSize.padded,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckInShell extends StatelessWidget {
  final Color accent;
  final Widget child;

  const _CheckInShell({super.key, required this.accent, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slateBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: child,
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: ColoredBox(color: accent),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArrivalThumb extends StatelessWidget {
  final String asset;
  final double size;

  const _ArrivalThumb({required this.asset, required this.size});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: EventHeroPhoto(asset: asset, width: size, height: size),
    );
  }
}

class _PendingCheckIn extends StatelessWidget {
  final HomeArrival arrival;
  final int nextStreak;
  final VoidCallback onCheckIn;

  const _PendingCheckIn({
    super.key,
    required this.arrival,
    required this.nextStreak,
    required this.onCheckIn,
  });

  @override
  Widget build(BuildContext context) {
    return _CheckInShell(
      accent: AppColors.successGreen,
      child: Row(
        children: [
          _ArrivalThumb(asset: arrival.photoAsset, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const ViajaChip(
                  label: 'Di lokasi',
                  icon: Icons.place_rounded,
                  backgroundColor: AppColors.successGreenPastel,
                  textColor: AppColors.successGreenText,
                  fontSize: 9,
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kamu sudah tiba di ${arrival.destinationName}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextDark,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    ViajaChip(
                      label: '+${arrival.xpReward} XP',
                      icon: Icons.flash_on_rounded,
                      backgroundColor: AppColors.rewardAmberPastel,
                      textColor: AppColors.rewardAmberText,
                      fontSize: 9,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                    ),
                    ViajaChip(
                      label: 'Streak jadi $nextStreak hari',
                      icon: Icons.local_fire_department_rounded,
                      backgroundColor: AppColors.streakOrangePastel,
                      textColor: AppColors.streakOrangeText,
                      iconColor: AppColors.streakOrange,
                      fontSize: 9,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: onCheckIn,
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 14),
            label: Text(
              'Check-in',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.successGreenText,
              backgroundColor: AppColors.successGreenPastel,
              side: const BorderSide(color: AppColors.successGreen),
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              tapTargetSize: MaterialTapTargetSize.padded,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletedCheckIn extends StatelessWidget {
  final HomeArrival arrival;

  const _CompletedCheckIn({super.key, required this.arrival});

  @override
  Widget build(BuildContext context) {
    return _CheckInShell(
      accent: AppColors.successGreenPastel,
      child: Row(
        children: [
          _ArrivalThumb(asset: arrival.photoAsset, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  arrival.destinationName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextMedium,
                  ),
                ),
                const SizedBox(height: 2),
                ViajaChip(
                  label: 'Sudah check-in · +${arrival.xpReward} XP',
                  icon: Icons.check_circle_rounded,
                  backgroundColor: AppColors.successGreenPastel,
                  textColor: AppColors.successGreenText,
                  fontSize: 9,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.verified_rounded,
            size: 18,
            color: AppColors.successGreen,
          ),
        ],
      ),
    );
  }
}
