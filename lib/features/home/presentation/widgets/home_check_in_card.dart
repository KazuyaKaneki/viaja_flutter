import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/domain/models/home_arrival.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/scan_qr_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

Future<void> startHomeCheckIn(BuildContext context, WidgetRef ref) async {
  final router = GoRouter.maybeOf(context);
  final checkedIn = router != null
      ? await router.push<bool>(AppRoutes.scanQr)
      : await Navigator.of(
          context,
        ).push<bool>(MaterialPageRoute(builder: (_) => const ScanQrView()));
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
        categoryLabel: arrival.categoryLabel,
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
  final String categoryLabel;
  final VoidCallback onNavigate;

  const HomeNavigatingCard({
    super.key,
    required this.destinationName,
    required this.distanceLabel,
    required this.photoAsset,
    required this.travelLabel,
    required this.openUntilLabel,
    required this.xpReward,
    this.categoryLabel = '',
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedCategory = categoryLabel.trim();
    final metaLine = [
      if (travelLabel.trim().isNotEmpty) travelLabel.trim(),
      if (openUntilLabel.trim().isNotEmpty) openUntilLabel.trim(),
    ].join('  ·  ');

    return _SpotlightHeroShell(
      key: const ValueKey('home-navigating-card'),
      height: 224,
      borderRadius: 22,
      fallbackColor: AppColors.heroSpotlightBlueDeep,
      shadowColor: AppColors.coastalSkyDeep.withValues(alpha: 0.18),
      photoAsset: photoAsset,
      scrim: AppColors.heroSpotlightBlueScrim,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SpotlightTopRow(
            left: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.coastalSkyDeep,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.near_me_rounded,
                    size: 11,
                    color: AppColors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    distanceLabel.trim().isNotEmpty
                        ? 'TERDEKAT · ${distanceLabel.trim().toUpperCase()}'
                        : 'TERDEKAT DARIMU',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
            right: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (normalizedCategory.isNotEmpty) ...[
                  Container(
                    constraints: const BoxConstraints(maxWidth: 132),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.explore_outlined,
                          size: 11,
                          color: AppColors.coastalNavy,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            normalizedCategory,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.coastalNavy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.briefingAmberPillBg,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: AppColors.rewardAmberBorder),
                  ),
                  child: Text(
                    '+$xpReward XP',
                    style: GoogleFonts.poppins(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.briefingAmberText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                destinationName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                  height: 1.2,
                ),
              ),
              if (metaLine.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  metaLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.coastalSkyLight,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ElevatedButton.icon(
                  key: const ValueKey('home-navigating-button'),
                  onPressed: onNavigate,
                  icon: const Icon(Icons.navigation_rounded, size: 16),
                  label: Text(
                    'Navigasi ke Lokasi',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.coastalSkyDeep,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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
    final normalizedCategory = arrival.categoryLabel.trim();

    return _SpotlightHeroShell(
      height: 224,
      borderRadius: 22,
      fallbackColor: AppColors.journeyForestText,
      shadowColor: AppColors.journeyForestText.withValues(alpha: 0.18),
      photoAsset: arrival.photoAsset,
      scrim: AppColors.heroSpotlightGreenScrim,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SpotlightTopRow(
            left: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.sunriseSafeGreen,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 11,
                    color: AppColors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'KAMU SUDAH TIBA',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
            right: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (normalizedCategory.isNotEmpty) ...[
                  Container(
                    constraints: const BoxConstraints(maxWidth: 132),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      normalizedCategory,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.statMintText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.statPeachPastel,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: AppColors.tierBronze),
                  ),
                  child: Text(
                    'Streak → $nextStreak Hari',
                    style: GoogleFonts.poppins(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.statPeachText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                arrival.destinationName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Scan QR di lokasi untuk klaim +${arrival.xpReward} XP',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.heroSpotlightMintText,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: onCheckIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.statMintText,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Check-in',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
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
    final normalizedCategory = arrival.categoryLabel.trim();

    return _SpotlightHeroShell(
      height: 106,
      borderRadius: 18,
      fallbackColor: AppColors.journeyForestText,
      shadowColor: AppColors.journeyForestText.withValues(alpha: 0.14),
      photoAsset: arrival.photoAsset,
      scrim: AppColors.heroSpotlightDoneScrim,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (normalizedCategory.isNotEmpty)
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      normalizedCategory,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.statMintText,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.statMintPastel,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 12,
                      color: AppColors.statMintText,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'SUDAH CHECK-IN',
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.statMintText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  arrival.destinationName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '+${arrival.xpReward} XP diterima',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.heroSpotlightMintText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpotlightTopRow extends StatelessWidget {
  final Widget left;
  final Widget right;

  const _SpotlightTopRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [left, const SizedBox(width: 6), right],
            ),
          ),
        );
      },
    );
  }
}

class _SpotlightHeroShell extends StatelessWidget {
  final double height;
  final double borderRadius;
  final Color fallbackColor;
  final Color shadowColor;
  final String photoAsset;
  final Gradient scrim;
  final Widget child;

  const _SpotlightHeroShell({
    super.key,
    required this.height,
    required this.borderRadius,
    required this.fallbackColor,
    required this.shadowColor,
    required this.photoAsset,
    required this.scrim,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      height: height,
      decoration: BoxDecoration(
        color: fallbackColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            EventHeroPhoto(
              asset: photoAsset,
              width: double.infinity,
              height: double.infinity,
            ),
            DecoratedBox(decoration: BoxDecoration(gradient: scrim)),
            Padding(padding: const EdgeInsets.all(14), child: child),
          ],
        ),
      ),
    );
  }
}
