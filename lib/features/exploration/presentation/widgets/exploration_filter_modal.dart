import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/home/domain/models/daily_mission.dart';
import 'package:viaja_app/features/home/presentation/view_models/daily_mission_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExplorationFilterModal extends ConsumerStatefulWidget {
  const ExplorationFilterModal({super.key});

  @override
  ConsumerState<ExplorationFilterModal> createState() =>
      _ExplorationFilterModalState();
}

class _ExplorationFilterModalState
    extends ConsumerState<ExplorationFilterModal> {
  late ExplorationFilters _draftFilters;

  @override
  void initState() {
    super.initState();
    _draftFilters = ref.read(explorationViewModelProvider).filters;
  }

  Color _getCategoryDotColor(ExplorationCategory category) {
    switch (category) {
      case ExplorationCategory.gunungAlam:
        return AppColors.successGreen;
      case ExplorationCategory.wisataBudaya:
        return AppColors.rewardAmber;
      case ExplorationCategory.kuliner:
        return AppColors.streakOrange;
      case ExplorationCategory.bahari:
        return AppColors.infoCyan;
    }
  }

  void _toggleCategory(ExplorationCategory category) {
    final updated = Set<ExplorationCategory>.from(
      _draftFilters.selectedCategories,
    );
    if (updated.contains(category)) {
      updated.remove(category);
    } else {
      updated.add(category);
    }
    setState(() {
      _draftFilters = _draftFilters.copyWith(
        selectedCategories: Set.unmodifiable(updated),
      );
    });
  }

  Widget _buildCategoryChip({
    required Key key,
    required String label,
    required Color dotColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
             color: Colors.transparent,
             child: InkWell(
               borderRadius: BorderRadius.circular(16),
               key: key,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandBluePastel : AppColors.cardWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.brandBlue : AppColors.slateBorder,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.brandBlueDark
                    : AppColors.slateTextDark,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 4),
              const Icon(
                Icons.check_rounded,
                size: 14,
                color: AppColors.brandBlueDark,
              ),
            ],
          ],
        ),
      ),
             ),
           );
  }

  Widget _buildRatingPill({
    required Key key,
    required String label,
    required double rating,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
               color: Colors.transparent,
               child: InkWell(
                 borderRadius: BorderRadius.circular(10),
                 key: key,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.brandBlue : AppColors.cardWhite,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.brandBlue : AppColors.slateBorder,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.cardWhite
                    : AppColors.slateTextDark,
              ),
            ),
          ),
        ),
               ),
             ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(explorationViewModelProvider);
    final repository = ref.read(explorationRepositoryProvider);
    final favorites = ref.watch(explorationFavoritesProvider);
    final clock = ref.read(currentTimeProvider);
    final searchedPlace = ref.watch(explorationSearchedPlaceProvider);
    final selectedRegion = ref.watch(explorationSelectedRegionProvider);
    final user =
        searchedPlace?.latLng ??
        ref.watch(userLocationProvider).effectiveFix.latLng;
    final center = ref.watch(explorationSearchCenterProvider);
    final checkedInIds = ref.watch(checkedInDestinationsProvider).keys.toSet();
    final draftRadius = _draftFilters.maxRadiusKm;
    final effectiveFilters =
        searchedPlace == null ||
            (draftRadius != null &&
                draftRadius >= explorationSearchedPlaceRadiusKm)
        ? _draftFilters
        : _draftFilters.copyWith(maxRadiusKm: explorationSearchedPlaceRadiusKm);
    final dailyMissions = ref.watch(dailyMissionProvider).missions;
    final DailyMission? unclaimedDailyMission = dailyMissions
        .where((m) => !m.isCompleted)
        .firstOrNull;
    final regionId =
        searchedPlace != null ||
            state.searchQuery.trim().isNotEmpty ||
            selectedRegion.id == ExplorationRegions.allRegionId
        ? null
        : selectedRegion.id;

    final dynamicCount = repository
        .queryDestinations(
          filters: effectiveFilters,
          tab: state.tab,
          sortBy: state.sortBy,
          query: state.searchQuery,
          favoriteIds: favorites,
          subFilters: state.subFilters,
          checkedInIds: checkedInIds,
          userLatitude: user.latitude,
          userLongitude: user.longitude,
          currentTime: clock(),
          centerLatitude: center?.latitude,
          centerLongitude: center?.longitude,
          regionId: regionId,
        )
        .length;

    final screenHeight = MediaQuery.of(context).size.height;
    final maxModalHeight = screenHeight * 0.88;

    return ClippedSheetSurface(
      constraints: BoxConstraints(maxHeight: maxModalHeight),
      color: AppColors.cardWhite,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      boxShadow: const [
        BoxShadow(
          color: AppColors.shadowMedium,
          blurRadius: 16,
          offset: Offset(0, -4),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.slateBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          'Filter Destinasi',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slateTextDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (_draftFilters.activeFilterCount > 0) ...[
                        const SizedBox(width: 8),
                        ViajaChip(
                          label: '${_draftFilters.activeFilterCount} Aktif',
                          backgroundColor: AppColors.brandBluePastel,
                          textColor: AppColors.brandBlueDark,
                          fontSize: 11,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    key: const ValueKey('filter-modal-close-button'),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.pageBackground,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.slateDivider),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Kategori',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextDark,
                        ),
                      ),
                      Text(
                        'Pilih multi',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildCategoryChip(
                        key: const ValueKey('filter-category-all'),
                        label: 'Semua',
                        dotColor: AppColors.slateTextMuted,
                        isSelected: _draftFilters.selectedCategories.isEmpty,
                        onTap: () {
                          setState(() {
                            _draftFilters = _draftFilters.copyWith(
                              selectedCategories: const {},
                            );
                          });
                        },
                      ),
                      for (final category in ExplorationCategory.values)
                        _buildCategoryChip(
                          key: ValueKey('filter-category-${category.name}'),
                          label: category.label,
                          dotColor: _getCategoryDotColor(category),
                          isSelected: _draftFilters.selectedCategories.contains(
                            category,
                          ),
                          onTap: () => _toggleCategory(category),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.gps_fixed_rounded,
                            size: 16,
                            color: AppColors.brandBlue,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Radius Jarak',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slateTextDark,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_draftFilters.maxRadiusKm != null) ...[
                            InkWell(
                              key: const ValueKey('filter-radius-free-button'),
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                setState(() {
                                  _draftFilters = _draftFilters.copyWith(
                                    maxRadiusKm: null,
                                  );
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.pageBackground,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.slateBorder,
                                  ),
                                ),
                                child: Text(
                                  'Bebas',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.slateTextMuted,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.brandBluePastel,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _draftFilters.maxRadiusKm == null
                                  ? 'Bebas'
                                  : '${_draftFilters.maxRadiusKm!.round()} km',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandBlueDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _draftFilters.maxRadiusKm == null
                        ? 'Tanpa batas jarak · seluruh wilayah terpilih'
                        : 'Rekomendasi jalan santai',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.brandBlue,
                      inactiveTrackColor: AppColors.slateBorder,
                      thumbColor: AppColors.brandBlue,
                      overlayColor: AppColors.brandBlue.withValues(alpha: 0.15),
                      trackHeight: 4,
                    ),
                    child: Slider(
                      key: const ValueKey('filter-radius-slider'),
                      value: _draftFilters.maxRadiusKm ?? 20.0,
                      min: 1.0,
                      max: 20.0,
                      divisions: 19,
                      onChanged: (val) {
                        setState(() {
                          _draftFilters = _draftFilters.copyWith(
                            maxRadiusKm: val,
                          );
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.slateBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 20,
                          color: AppColors.brandBlue,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Buka Sekarang',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.slateTextDark,
                                ),
                              ),
                              Text(
                                'Hanya tampilkan tempat yang sedang beroperasi',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.slateTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          key: const ValueKey('filter-open-now-switch'),
                          value: _draftFilters.onlyOpenNow,
                          activeThumbColor: AppColors.brandBlue,
                          onChanged: (val) {
                            setState(() {
                              _draftFilters = _draftFilters.copyWith(
                                onlyOpenNow: val,
                              );
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: AppColors.rewardAmber,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Rating Minimum',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slateTextDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Berdasarkan ulasan traveler',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildRatingPill(
                        key: const ValueKey('filter-rating-0.0'),
                        label: 'Semua',
                        rating: 0.0,
                        isSelected: _draftFilters.minRating == 0.0,
                        onTap: () {
                          setState(() {
                            _draftFilters = _draftFilters.copyWith(
                              minRating: 0.0,
                            );
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildRatingPill(
                        key: const ValueKey('filter-rating-3.0'),
                        label: '3+ ★',
                        rating: 3.0,
                        isSelected: _draftFilters.minRating == 3.0,
                        onTap: () {
                          setState(() {
                            _draftFilters = _draftFilters.copyWith(
                              minRating: 3.0,
                            );
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildRatingPill(
                        key: const ValueKey('filter-rating-4.0'),
                        label: '4+ ★',
                        rating: 4.0,
                        isSelected: _draftFilters.minRating == 4.0,
                        onTap: () {
                          setState(() {
                            _draftFilters = _draftFilters.copyWith(
                              minRating: 4.0,
                            );
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildRatingPill(
                        key: const ValueKey('filter-rating-4.5'),
                        label: '4.5+ ★',
                        rating: 4.5,
                        isSelected: _draftFilters.minRating == 4.5,
                        onTap: () {
                          setState(() {
                            _draftFilters = _draftFilters.copyWith(
                              minRating: 4.5,
                            );
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(
                        Icons.payments_outlined,
                        size: 18,
                        color: AppColors.successGreenDark,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Harga Tiket',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Tiket masuk termurah',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (label, price) in const [
                        ('Semua', null),
                        ('Gratis', 0),
                        ('≤ Rp 25rb', 25000),
                        ('≤ Rp 50rb', 50000),
                      ])
                        _buildCategoryChip(
                          key: ValueKey('filter-price-${price ?? 'all'}'),
                          label: label,
                          dotColor: AppColors.successGreen,
                          isSelected: _draftFilters.maxTicketPrice == price,
                          onTap: () {
                            setState(() {
                              _draftFilters = _draftFilters.copyWith(
                                maxTicketPrice: price,
                              );
                            });
                          },
                        ),
                    ],
                  ),
                  if (unclaimedDailyMission != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      key: const ValueKey('filter-daily-mission-banner'),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.statPeachPastel,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.rewardAmberBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.military_tech_rounded,
                            size: 24,
                            color: AppColors.rewardAmberDark,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        unclaimedDailyMission.isClaimable
                                            ? 'Misi Harian Siap Diklaim!'
                                            : 'Misi Harian Tersedia!',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.slateTextDark,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    ViajaChip(
                                      label: '+${unclaimedDailyMission.xpReward} XP',
                                      backgroundColor:
                                          AppColors.rewardAmberPastel,
                                      textColor: AppColors.rewardAmberText,
                                      fontSize: 9,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  unclaimedDailyMission.subtitle.isNotEmpty
                                      ? unclaimedDailyMission.subtitle
                                      : unclaimedDailyMission.title,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.slateTextMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 8,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    key: const ValueKey('filter-modal-reset-button'),
                  onTap: () {
                    setState(() {
                      _draftFilters = const ExplorationFilters();
                    });
                  },
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.pageBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.slateBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.refresh_rounded,
                          size: 16,
                          color: AppColors.slateTextDark,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Reset',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Material(
                           color: Colors.transparent,
                           child: InkWell(
                             borderRadius: BorderRadius.circular(12),
                             key: const ValueKey('filter-modal-apply-button'),
                    onTap: () {
                      ref
                          .read(explorationViewModelProvider.notifier)
                          .applyFilters(_draftFilters);
                      Navigator.of(context).pop(true);
                    },
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.brandBlue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          'Terapkan Filter ($dynamicCount Hasil)',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                    ),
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
