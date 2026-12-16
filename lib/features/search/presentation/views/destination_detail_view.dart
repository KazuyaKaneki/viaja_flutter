import 'package:viaja_app/core/widgets/category_chip.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/core/widgets/viaja_animations.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/core/utils/app_share_links.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_photo_assets.dart';
import 'package:viaja_app/core/data/mission_badge_catalog.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/mission_badge_medallion.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/rating_stars.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/domain/models/destination_review.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_reviews_view.dart';
import 'package:viaja_app/features/search/presentation/views/write_review_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_back_button.dart';

class DestinationDetailView extends ConsumerStatefulWidget {
  final String destinationId;

  const DestinationDetailView({required this.destinationId, super.key});

  @override
  ConsumerState<DestinationDetailView> createState() =>
      _DestinationDetailViewState();
}

class _DestinationDetailViewState extends ConsumerState<DestinationDetailView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(searchViewModelProvider.notifier)
          .loadReviews(widget.destinationId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinationId = widget.destinationId;
    final viewModel = ref.read(searchViewModelProvider.notifier);
    final explorationDestination = ref
        .watch(explorationRepositoryProvider)
        .getDestinationById(destinationId);
    final destination =
        viewModel.destinationById(destinationId) ??
        (explorationDestination != null
            ? _destinationFromExploration(explorationDestination)
            : null);
    if (destination == null) return const _DestinationNotFoundView();
    final state = ref.watch(searchViewModelProvider);
    final reviews = viewModel.reviewsFor(destinationId);
    final currentRating = viewModel.averageRatingFor(destinationId);

    return Scaffold(
      backgroundColor: context.pageBg,
      body: Column(
        children: [
          _DetailHeader(
            isFavorite: state.favorites.contains(destination.id),
            shareText:
                '${destination.name} · ${destination.location}\nJelajahi destinasi ini di Viaja: ${AppShareLinks.destination(destination.id)}',
            onFavoriteTap: () => viewModel.toggleFavorite(destination.id),
            onBack: () => AppNav.maybePop(context),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await viewModel.loadReviews(destinationId);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ResponsiveCenter(
                  maxWidth: 1120,
                  child: ResponsiveLayout.isDesktop(context)
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 36),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _HeroCard(destination: destination),
                                    _MainInfoCard(
                                      destination: destination,
                                      rating: currentRating,
                                      reviewCount: viewModel.reviewCountFor(
                                        destinationId,
                                      ),
                                    ),
                                    _MissionCard(
                                      destination: destination,
                                      explorationDestination:
                                          explorationDestination,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 6,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _AboutCard(aboutText: destination.about),
                                    _FacilitiesCard(
                                      destination: destination,
                                      onWriteReview: () async {
                                        viewModel.beginReview(destination.id);
                                        await AppNav.pushPage<bool>(
                                          context,
                                          AppRoutes.withQuery(
                                            AppRoutes.writeReview,
                                            {'destinationId': destination.id},
                                          ),
                                          builder: (context) => WriteReviewView(
                                            destinationId: destination.id,
                                          ),
                                        );
                                      },
                                    ),
                                    _ReviewsCard(
                                      reviews: reviews,
                                      onViewAll: () => AppNav.pushPage(
                                        context,
                                        AppRoutes.withQuery(
                                          AppRoutes.destinationReviews,
                                          {'destinationId': destination.id},
                                        ),
                                        builder: (context) =>
                                            DestinationReviewsView(
                                              destinationId: destination.id,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _HeroCard(destination: destination),
                            _MainInfoCard(
                              destination: destination,
                              rating: currentRating,
                              reviewCount: viewModel.reviewCountFor(
                                destinationId,
                              ),
                            ),
                            _MissionCard(
                              destination: destination,
                              explorationDestination: explorationDestination,
                            ),
                            _AboutCard(aboutText: destination.about),
                            _FacilitiesCard(
                              destination: destination,
                              onWriteReview: () async {
                                viewModel.beginReview(destination.id);
                                await AppNav.pushPage<bool>(
                                  context,
                                  AppRoutes.withQuery(AppRoutes.writeReview, {
                                    'destinationId': destination.id,
                                  }),
                                  builder: (context) => WriteReviewView(
                                    destinationId: destination.id,
                                  ),
                                );
                              },
                            ),
                            _ReviewsCard(
                              reviews: reviews,
                              onViewAll: () => AppNav.pushPage(
                                context,
                                AppRoutes.withQuery(
                                  AppRoutes.destinationReviews,
                                  {'destinationId': destination.id},
                                ),
                                builder: (context) => DestinationReviewsView(
                                  destinationId: destination.id,
                                ),
                              ),
                            ),
                            const SizedBox(height: 36),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
        decoration: BoxDecoration(
          color: context.cardBg,
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 10,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: ResponsiveCenter(
            maxWidth: 1120,
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref
                      .read(explorationFocusDestinationProvider.notifier)
                      .focus(destination.id);
                  ref.read(homeViewModelProvider.notifier).setNavIndex(1);
                  AppNav.popToRoot(context, goLocation: AppRoutes.exploration);
                },
                icon: const Icon(
                  Icons.navigation_rounded,
                  color: AppColors.cardWhite,
                  size: 20,
                ),
                label: Text(
                  'Mulai Eksplorasi',
                  style: GoogleFonts.poppins(
                    color: AppColors.cardWhite,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  final bool isFavorite;
  final String shareText;
  final VoidCallback onFavoriteTap;
  final VoidCallback onBack;

  const _DetailHeader({
    required this.isFavorite,
    required this.shareText,
    required this.onFavoriteTap,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.brandBlue,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.brandBlue,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowBrand,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: ResponsiveCenter(
            maxWidth: 1120,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: SearchBackButton(
                      padding: EdgeInsets.zero,
                      onPressed: onBack,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Detail Destinasi',
                        style: GoogleFonts.poppins(
                          color: AppColors.cardWhite,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: Material(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.share_rounded,
                          color: context.textMuted,
                          size: 20,
                        ),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: shareText));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Tautan destinasi berhasil disalin!',
                                style: GoogleFonts.poppins(
                                  color: AppColors.cardWhite,
                                ),
                              ),
                              backgroundColor: AppColors.brandBlue,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: Material(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        onTap: onFavoriteTap,
                        borderRadius: BorderRadius.circular(10),
                        child: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFavorite
                              ? AppColors.socialPinkDark
                              : context.textMuted,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final Destination destination;

  const _HeroCard({required this.destination});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: Container(
        height: 210,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ViajaHero(
                tag: 'dest-cover-${destination.id}',
                child: DestinationImage(
                  imagePath: destination.imagePath,
                  fit: BoxFit.cover,
                  iconSize: 52,
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: CategoryChip(
                  label: destination.category,
                  compact: true,
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandBlue,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadowBrand,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.navigation_rounded,
                        size: 11,
                        color: AppColors.cardWhite,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        AppNumberFormatter.formatDistanceKm(
                          destination.distanceKm,
                        ),
                        style: GoogleFonts.poppins(
                          color: AppColors.cardWhite,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MainInfoCard extends StatelessWidget {
  final Destination destination;
  final double rating;
  final int reviewCount;

  const _MainInfoCard({
    required this.destination,
    required this.rating,
    required this.reviewCount,
  });

  String _formatReviewCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return '$count';
  }

  @override
  Widget build(BuildContext context) {
    final tagline = destination.tagline.trim();
    final address = destination.fullAddress.isNotEmpty
        ? destination.fullAddress
        : destination.location;

    return Container(
      margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: tagline.isNotEmpty
                    ? Text(
                        tagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: context.brandColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? AppColors.rewardAmber.withValues(alpha: 0.16)
                      : AppColors.rewardAmberPastel,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.rewardAmber,
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      rating.toStringAsFixed(1),
                      style: GoogleFonts.poppins(
                        color: context.isDarkMode
                            ? AppColors.rewardAmber
                            : AppColors.rewardAmberText,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '(${_formatReviewCount(reviewCount)})',
                      style: GoogleFonts.poppins(
                        color: context.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            destination.name,
            style: GoogleFonts.poppins(
              color: context.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.location_on_outlined,
                  color: context.brandColor,
                  size: 15,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  address,
                  style: GoogleFonts.poppins(
                    color: context.textMuted,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  icon: Icons.schedule_rounded,
                  title: 'Buka Hari Ini',
                  value: destination.openingHours.trim().isNotEmpty
                      ? destination.openingHours
                      : 'Belum ada info',
                  valueColor: context.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoTile(
                  icon: Icons.confirmation_number_outlined,
                  title: 'Tiket Reguler',
                  value: destination.ticketPrice.trim().isNotEmpty
                      ? destination.ticketPrice
                      : 'Belum ada info',
                  valueColor: context.brandColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color valueColor;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: context.isDarkMode ? context.subtleBg : AppColors.skyBlueBadge,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? AppColors.brandBlue.withValues(alpha: 0.16)
                  : AppColors.brandBluePastel,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: context.brandColor, size: 17),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: context.textMuted,
                    fontSize: 9,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: valueColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Destination _destinationFromExploration(ExplorationDestination item) {
  final coverImage = DestinationPhotoAssets.resolveCover(
    remoteUrl: item.assetPath,
    id: item.id,
    name: item.name,
  );
  final locationLabel =
      (item.regionLabel != null && item.regionLabel!.trim().isNotEmpty)
      ? item.regionLabel!.trim()
      : item.address;
  return Destination(
    id: item.id,
    name: item.name,
    location: locationLabel,
    description: item.description,
    about: item.description.isNotEmpty
        ? item.description
        : '${item.name} merupakan destinasi ${item.displayCategory.toLowerCase()} di $locationLabel.',
    rating: item.rating,
    reviewCount: item.reviewCount,
    distanceKm: (item.distanceMeters ?? 0) / 1000,
    imagePath: coverImage,
    category: item.displayCategory,
    tags: [item.displayCategory],
    xpReward: item.xpReward,
    coordinates:
        '${item.latitude.toStringAsFixed(4)}, ${item.longitude.toStringAsFixed(4)}',
    adventureCategory: item.displayCategory,
    openingHours: item.openingHours,
    ticketPrice: item.ticketPrice,
    facilities: const [],
    fullAddress: item.address,
    missionTitle: item.mission?.title,
    missionDescription: item.mission != null
        ? '${item.mission!.waypointCount} waypoint · ±${item.mission!.durationMinutes} mnt'
        : null,
    missionXp: item.mission?.xpReward,
    missionWaypointCount: item.mission?.waypointCount,
    weatherCondition: item.weatherText.isNotEmpty ? item.weatherText : 'Belum ada info',
    bestVisitTime: item.bestTimeText.isNotEmpty
        ? item.bestTimeText
        : 'Belum ada info',
    uvIndex: item.uvIndexText.isNotEmpty ? item.uvIndexText : 'Belum ada info',
  );
}

class _MissionCard extends ConsumerWidget {
  final Destination destination;
  final ExplorationDestination? explorationDestination;

  const _MissionCard({required this.destination, this.explorationDestination});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerMission = explorationDestination != null
        ? ref.watch(destinationMissionProvider(explorationDestination!))
        : null;
    final serverId = explorationDestination?.serverId;
    final serverQuest = serverId != null
        ? ref.watch(
            hubMisiViewModelProvider.select(
              (s) => s.serverQuests
                  .where((q) => q.destinationId == serverId)
                  .firstOrNull,
            ),
          )
        : null;

    final String? title;
    final String? description;
    final int xp;
    final String missionId;

    if (providerMission != null) {
      title = providerMission.title;
      description =
          (destination.missionDescription != null &&
              destination.missionDescription!.isNotEmpty)
          ? destination.missionDescription
          : '${providerMission.waypointCount} waypoint · ±${providerMission.durationMinutes} mnt';
      xp = providerMission.xpReward > 0
          ? providerMission.xpReward
          : destination.xpReward;
      missionId = providerMission.id;
    } else if (serverQuest != null) {
      title = serverQuest.title;
      description = serverQuest.waypointCount > 0
          ? '${serverQuest.waypointCount} waypoint · ±${serverQuest.durationMinutes} mnt'
          : (serverQuest.subtitle.isNotEmpty ? serverQuest.subtitle : null);
      xp = serverQuest.xpReward;
      missionId = serverQuest.id;
    } else if (explorationDestination == null &&
        destination.missionTitle != null &&
        destination.missionTitle!.isNotEmpty) {
      title = destination.missionTitle;
      description = destination.missionDescription;
      xp = destination.missionXp ?? destination.xpReward;
      missionId = '${destination.id}-mission';
    } else {
      title = null;
      description = null;
      xp = 0;
      missionId = '';
    }

    if (title == null || title.isEmpty) {
      return Container(
        key: const ValueKey('destination-detail-no-mission-card'),
        margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: context.subtleBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.explore_off_outlined,
                color: context.textMuted,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Misi tidak tersedia',
                    style: GoogleFonts.poppins(
                      color: context.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Destinasi ini belum memiliki misi aktif. Kamu tetap bisa check-in & menjelajah lokasi.',
                    style: GoogleFonts.poppins(
                      color: context.textMuted,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final badge = MissionBadgeCatalog.forMission(
      missionId: missionId,
      title: title,
      xpReward: xp,
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.destinationMissionGradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowBrand,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.cardWhite.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.explore_outlined,
                        color: AppColors.cardWhite,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'MISI WAYPOINT AKTIF',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: AppColors.cardWhite,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.rewardAmber,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      color: AppColors.slateTextDark,
                      size: 13,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '+${AppNumberFormatter.formatThousands(xp)} XP',
                      style: GoogleFonts.poppins(
                        color: AppColors.slateTextDark,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.poppins(
              color: AppColors.cardWhite,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (description != null && description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              description,
              style: GoogleFonts.poppins(
                color: AppColors.cardWhite.withValues(alpha: 0.9),
                fontSize: 10,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 12),
          MissionBadgeStrip(badge: badge, isEarned: false),
        ],
      ),
    );
  }
}

class _AboutCard extends StatefulWidget {
  final String aboutText;

  const _AboutCard({required this.aboutText});

  @override
  State<_AboutCard> createState() => _AboutCardState();
}

class _AboutCardState extends State<_AboutCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final trimmed = widget.aboutText.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();

    final bodyStyle = GoogleFonts.poppins(
      color: context.textSecondary,
      fontSize: 11,
      height: 1.6,
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tentang Destinasi',
            style: GoogleFonts.poppins(
              color: context.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final painter = TextPainter(
                text: TextSpan(text: trimmed, style: bodyStyle),
                maxLines: 3,
                textDirection: TextDirection.ltr,
              )..layout(maxWidth: constraints.maxWidth);
              final hasOverflow = painter.didExceedMaxLines;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trimmed,
                    maxLines: _isExpanded ? null : 3,
                    overflow: _isExpanded
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    style: bodyStyle,
                  ),
                  if (hasOverflow) ...[
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => setState(() => _isExpanded = !_isExpanded),
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _isExpanded ? 'Tutup' : 'Baca Selengkapnya',
                              style: GoogleFonts.poppins(
                                color: context.brandColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              _isExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: context.brandColor,
                              size: 15,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FacilitiesCard extends StatelessWidget {
  final Destination destination;
  final VoidCallback onWriteReview;

  const _FacilitiesCard({
    required this.destination,
    required this.onWriteReview,
  });

  IconData _iconForFacility(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('parkir')) return Icons.local_parking_outlined;
    if (lower.contains('mushola') || lower.contains('masjid')) {
      return Icons.mosque_outlined;
    }
    if (lower.contains('pemandu')) return Icons.person_outline_rounded;
    if (lower.contains('difabel')) return Icons.accessible_rounded;
    if (lower.contains('kuliner') ||
        lower.contains('kafe') ||
        lower.contains('warung')) {
      return Icons.local_cafe_outlined;
    }
    if (lower.contains('oleh') || lower.contains('suvenir')) {
      return Icons.shopping_bag_outlined;
    }
    if (lower.contains('istirahat') || lower.contains('shelter')) {
      return Icons.chair_alt_outlined;
    }
    if (lower.contains('toilet') || lower.contains('wc')) {
      return Icons.wc_rounded;
    }
    if (lower.contains('pos') || lower.contains('tenda')) {
      return Icons.flag_outlined;
    }
    if (lower.contains('air')) return Icons.water_drop_outlined;
    if (lower.contains('foto')) return Icons.camera_alt_outlined;
    if (lower.contains('snorkeling') || lower.contains('selam')) {
      return Icons.scuba_diving_outlined;
    }
    if (lower.contains('perahu') || lower.contains('dermaga')) {
      return Icons.directions_boat_outlined;
    }
    return Icons.check_circle_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final List<DestinationFacilityItem> items =
        destination.facilityItems.isNotEmpty
        ? destination.facilityItems
        : destination.facilities
              .map(
                (f) =>
                    DestinationFacilityItem(name: f, icon: _iconForFacility(f)),
              )
              .toList();

    return Container(
      margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (items.isNotEmpty) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Fasilitas & Akses',
                    style: GoogleFonts.poppins(
                      color: context.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  destination.facilityStatus,
                  style: GoogleFonts.poppins(
                    color: context.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final double tileWidth = (constraints.maxWidth - 16) / 3;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: items.take(6).map((item) {
                    return Container(
                      width: tileWidth,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? context.subtleBg
                            : AppColors.skyBlueBadge,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(item.icon, color: context.brandColor, size: 21),
                          const SizedBox(height: 5),
                          Text(
                            item.name,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              color: context.textSecondary,
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 14),
          ],
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.subtleBg
                  : AppColors.skyBlueBadge,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: context.isDarkMode
                    ? context.borderColor
                    : AppColors.brandBluePastel,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Pernah ke sini?',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: context.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'Bagikan ulasanmu',
                        style: GoogleFonts.poppins(
                          color: context.textMuted,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: onWriteReview,
                  icon: const Icon(Icons.edit_note_rounded, size: 15),
                  label: Text(
                    'Tulis Ulasan',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsCard extends StatelessWidget {
  final List<DestinationReview> reviews;
  final VoidCallback onViewAll;

  const _ReviewsCard({required this.reviews, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ulasan Penjelajah',
                  style: GoogleFonts.poppins(
                    color: context.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              InkWell(
                onTap: onViewAll,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Text(
                    'Lihat Semua',
                    style: GoogleFonts.poppins(
                      color: context.brandColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (reviews.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.rate_review_outlined,
                      color: context.brandColor,
                      size: 32,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Belum ada ulasan untuk destinasi ini.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: context.textMuted,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Jadilah yang pertama membagikan pengalaman!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: context.brandColor,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            _FeaturedReviewItem(review: reviews.first),
          ],
        ],
      ),
    );
  }
}

class _FeaturedReviewItem extends StatelessWidget {
  final DestinationReview review;

  const _FeaturedReviewItem({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.subtleBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: AppImagePath.image(
                  review.avatarPath,
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 34,
                    height: 34,
                    color: context.isDarkMode
                        ? AppColors.brandBlue.withValues(alpha: 0.16)
                        : AppColors.brandBluePastel,
                    child: Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: context.brandColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      review.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: context.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      review.authorLevel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: context.brandColor,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              RatingStars(rating: review.rating, size: 13),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '"${review.message}"',
            style: GoogleFonts.poppins(
              color: context.textSecondary,
              fontSize: 10,
              height: 1.45,
            ),
          ),
          if (review.photos.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: review.photos.take(4).map((photo) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AppPathImage(
                    path: photo,
                    width: 44,
                    height: 44,
                    filterQuality: FilterQuality.medium,
                    fallback: Container(
                      width: 44,
                      height: 44,
                      color: context.dividerColor,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _DestinationNotFoundView extends StatelessWidget {
  const _DestinationNotFoundView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.pageBg,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_off_rounded,
                color: context.brandColor,
                size: 40,
              ),
              const SizedBox(height: 8),
              Text(
                'Destinasi tidak ditemukan',
                style: GoogleFonts.poppins(color: context.textSecondary),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => AppNav.maybePop(context),
                child: Text(
                  'Kembali',
                  style: GoogleFonts.poppins(
                    color: context.brandColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
