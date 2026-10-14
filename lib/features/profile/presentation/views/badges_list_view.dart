import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';

class BadgesListView extends ConsumerWidget {
  const BadgesListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);
    final viewModel = ref.read(profileViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.chevron_left_rounded,
            size: 28,
            color: AppColors.cardWhite,
          ),
        ),
        title: Text(
          'Badge',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Koleksi Lencana',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tingkat Penjelajah Ahli • Level 14',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextLight,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  onSelected: (val) {
                    viewModel.setSelectedBadgeStatusFilter(val);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'Semua',
                      child: Text('Semua Status'),
                    ),
                    const PopupMenuItem(
                      value: 'Terbuka',
                      child: Text('Hanya yang Terbuka'),
                    ),
                    const PopupMenuItem(
                      value: 'Terkunci',
                      child: Text('Hanya yang Terkunci'),
                    ),
                    const PopupMenuItem(
                      value: 'Baru',
                      child: Text('Hanya Baru Selesai'),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.brandBlue),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.filter_list_rounded,
                          size: 14,
                          color: AppColors.brandBlue,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          state.selectedBadgeStatusFilter == 'Semua'
                              ? 'Filter'
                              : state.selectedBadgeStatusFilter,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.slateDivider),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Koleksi Terbuka',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.slateTextDark,
                              ),
                            ),
                            Text(
                              '22 / 51 Total Lencana Terbuka',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.slateTextLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.brandBluePastel,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '43%',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandBlueDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 22 / 51,
                      minHeight: 8,
                      backgroundColor: AppColors.slateDivider,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.brandBlue),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterPill(
                          label: 'Semua (51)',
                          category: BadgeCategory.all,
                          current: state.selectedBadgeCategory,
                          onTap: () => viewModel
                              .setSelectedBadgeCategory(BadgeCategory.all),
                        ),
                        const SizedBox(width: 8),
                        _buildFilterPill(
                          label: 'Langka & Event (8)',
                          category: BadgeCategory.rareAndEvent,
                          current: state.selectedBadgeCategory,
                          onTap: () => viewModel.setSelectedBadgeCategory(
                              BadgeCategory.rareAndEvent),
                        ),
                        const SizedBox(width: 8),
                        _buildFilterPill(
                          label: 'UNESCO (6)',
                          category: BadgeCategory.unesco,
                          current: state.selectedBadgeCategory,
                          onTap: () => viewModel
                              .setSelectedBadgeCategory(BadgeCategory.unesco),
                        ),
                        const SizedBox(width: 8),
                        _buildFilterPill(
                          label: 'Vulkanik (3)',
                          category: BadgeCategory.volcanic,
                          current: state.selectedBadgeCategory,
                          onTap: () => viewModel.setSelectedBadgeCategory(
                              BadgeCategory.volcanic),
                        ),
                        const SizedBox(width: 8),
                        _buildFilterPill(
                          label: 'Bahari (3)',
                          category: BadgeCategory.marine,
                          current: state.selectedBadgeCategory,
                          onTap: () => viewModel
                              .setSelectedBadgeCategory(BadgeCategory.marine),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (state.selectedBadgeCategory == BadgeCategory.all ||
                state.selectedBadgeCategory == BadgeCategory.rareAndEvent)
              _buildCategorySection(
                context,
                title: '⭐ Lencana Langka & Event',
                statusTag: '3 Terbuka',
                statusFilter: state.selectedBadgeStatusFilter,
                badges: state.badges
                    .where((b) => b.category == BadgeCategory.rareAndEvent)
                    .toList(),
              ),
            if (state.selectedBadgeCategory == BadgeCategory.all ||
                state.selectedBadgeCategory == BadgeCategory.unesco)
              _buildCategorySection(
                context,
                title: '🌐 Situs Warisan Dunia (UNESCO)',
                statusTag: '1/3 Terbuka',
                statusFilter: state.selectedBadgeStatusFilter,
                badges: state.badges
                    .where((b) => b.category == BadgeCategory.unesco)
                    .toList(),
              ),
            if (state.selectedBadgeCategory == BadgeCategory.all ||
                state.selectedBadgeCategory == BadgeCategory.volcanic)
              _buildCategorySection(
                context,
                title: '🌋 Penakluk Puncak & Vulkanik',
                statusTag: '2/3 Terbuka',
                statusFilter: state.selectedBadgeStatusFilter,
                badges: state.badges
                    .where((b) => b.category == BadgeCategory.volcanic)
                    .toList(),
              ),
            if (state.selectedBadgeCategory == BadgeCategory.all ||
                state.selectedBadgeCategory == BadgeCategory.marine)
              _buildCategorySection(
                context,
                title: '🌊 Jelajah Bahari Nusantara',
                statusTag: '1/3 Terbuka',
                statusFilter: state.selectedBadgeStatusFilter,
                badges: state.badges
                    .where((b) => b.category == BadgeCategory.marine)
                    .toList(),
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPill({
    required String label,
    required BadgeCategory category,
    required BadgeCategory current,
    required VoidCallback onTap,
  }) {
    final isSelected = category == current;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandBlue : AppColors.slateDivider,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.cardWhite : AppColors.slateTextMedium,
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(
    BuildContext context, {
    required String title,
    required String statusTag,
    required String statusFilter,
    required List<ProfileBadge> badges,
  }) {
    final filtered = badges.where((b) {
      if (statusFilter == 'Terbuka') return b.isUnlocked;
      if (statusFilter == 'Terkunci') return !b.isUnlocked;
      if (statusFilter == 'Baru') return b.isNew;
      return true;
    }).toList();

    if (filtered.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusTag,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandBlueDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.58,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final badge = filtered[index];
              return _buildBadgeCard(context, badge);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeCard(BuildContext context, ProfileBadge badge) {
    return InkWell(
      onTap: () {
        BadgeDetailSheet.show(context, badge);
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: badge.isNew
                ? AppColors.rewardAmberBorder
                : badge.isUnlocked
                    ? AppColors.brandBluePastel
                    : AppColors.slateDivider,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (badge.isNew)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.streakOrange,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Baru!',
                      style: GoogleFonts.poppins(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 8),
                if (badge.isUnlocked)
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: AppColors.successGreen,
                  )
                else
                  const Icon(
                    Icons.lock_rounded,
                    size: 14,
                    color: AppColors.slateTextLight,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: badge.isUnlocked
                    ? AppColors.brandBluePastel
                    : AppColors.slateDivider,
              ),
              child: Icon(
                _getBadgeIcon(badge.iconKey),
                size: 20,
                color: badge.isUnlocked
                    ? AppColors.brandBlue
                    : AppColors.slateTextLight,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              badge.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: badge.isUnlocked
                    ? AppColors.slateTextDark
                    : AppColors.slateTextLight,
              ),
            ),
            Text(
              badge.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 9,
                color: AppColors.slateTextMuted,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.rewardAmberPastel,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '+${badge.xpReward} XP',
                style: GoogleFonts.poppins(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: AppColors.rewardAmberText,
                ),
              ),
            ),
            const Spacer(),
            Container(
              width: double.infinity,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badge.isUnlocked
                    ? AppColors.brandBluePastel
                    : AppColors.pageBackgroundAlt,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge.isUnlocked ? 'Buka Detail' : '🔒 Terkunci',
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: badge.isUnlocked
                      ? AppColors.brandBlueDark
                      : AppColors.slateTextLight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getBadgeIcon(String key) {
    switch (key) {
      case 'star':
        return Icons.star_rounded;
      case 'ice':
        return Icons.ac_unit_rounded;
      case 'pin':
        return Icons.location_on_rounded;
      case 'leaf':
        return Icons.eco_rounded;
      case 'museum':
        return Icons.account_balance_rounded;
      case 'forest':
        return Icons.forest_rounded;
      case 'fire':
        return Icons.local_fire_department_rounded;
      case 'mountain':
        return Icons.terrain_rounded;
      case 'mountain_lake':
        return Icons.landscape_rounded;
      case 'water':
        return Icons.waves_rounded;
      case 'island':
        return Icons.travel_explore_rounded;
      case 'sailboat':
        return Icons.sailing_rounded;
      default:
        return Icons.military_tech_rounded;
    }
  }
}
