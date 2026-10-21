import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';

class _BadgeCategoryConfig {
  final BadgeCategory category;
  final String filterLabel;
  final String sectionTitle;

  const _BadgeCategoryConfig({
    required this.category,
    required this.filterLabel,
    required this.sectionTitle,
  });
}

class BadgesListView extends ConsumerWidget {
  const BadgesListView({super.key});

  static const List<_BadgeCategoryConfig> _categories = [
    _BadgeCategoryConfig(
      category: BadgeCategory.rareAndEvent,
      filterLabel: 'Langka & Event',
      sectionTitle: '⭐ Lencana Langka & Event',
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.unesco,
      filterLabel: 'UNESCO',
      sectionTitle: '🌐 Situs Warisan Dunia (UNESCO)',
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.volcanic,
      filterLabel: 'Vulkanik',
      sectionTitle: '🌋 Penakluk Puncak & Vulkanik',
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.marine,
      filterLabel: 'Bahari',
      sectionTitle: '🌊 Jelajah Bahari Nusantara',
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.regional,
      filterLabel: 'Wilayah',
      sectionTitle: '🧭 Penjelajah Wilayah',
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.streak,
      filterLabel: 'Streak',
      sectionTitle: '🔥 Penjaga Api Streak',
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.distance,
      filterLabel: 'Jarak Tempuh',
      sectionTitle: '🥾 Jarak Tempuh',
    ),
  ];

  static String _statusTag(BadgeCategoryStats stats) {
    if (stats.total > 0 && stats.unlocked == stats.total) {
      return '${stats.unlocked} Terbuka';
    }
    return '${stats.unlocked}/${stats.total} Terbuka';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);
    final viewModel = ref.read(profileViewModelProvider.notifier);
    final collection = state.badgeCollectionStats(BadgeCategory.all);

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 56,
        leading: const Center(
          child: Padding(
            padding: EdgeInsets.only(left: 14),
            child: ProfileBackButton(),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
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
                              '${collection.unlocked} / ${collection.total} Total Lencana Terbuka',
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
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandBluePastel,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${collection.percent}%',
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
                    child: LinearProgressIndicator(
                      value: collection.ratio,
                      minHeight: 8,
                      backgroundColor: AppColors.slateDivider,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.brandBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterPill(
                          label: 'Semua (${collection.total})',
                          category: BadgeCategory.all,
                          current: state.selectedBadgeCategory,
                          onTap: () => viewModel.setSelectedBadgeCategory(
                            BadgeCategory.all,
                          ),
                        ),
                        for (final config in _categories) ...[
                          const SizedBox(width: 8),
                          _buildFilterPill(
                            label:
                                '${config.filterLabel} (${state.badgeCollectionStats(config.category).total})',
                            category: config.category,
                            current: state.selectedBadgeCategory,
                            onTap: () => viewModel.setSelectedBadgeCategory(
                              config.category,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            for (final config in _categories)
              if (state.selectedBadgeCategory == BadgeCategory.all ||
                  state.selectedBadgeCategory == config.category)
                _buildCategorySection(
                  context,
                  title: config.sectionTitle,
                  statusTag: _statusTag(
                    state.listedBadgeStats(config.category),
                  ),
                  statusFilter: state.selectedBadgeStatusFilter,
                  badges: state.badgesInCategory(config.category),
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
      key: ValueKey('badge-card-${badge.id}'),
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
                      horizontal: 5,
                      vertical: 1,
                    ),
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
                gradient: badge.isUnlocked
                    ? BadgeVisualHelper.getBadgeGradient(
                        badge.iconKey,
                        category: badge.category,
                        isUnlocked: true,
                      )
                    : null,
                color: badge.isUnlocked ? null : AppColors.slateDivider,
              ),
              child: Icon(
                _getBadgeIcon(badge.iconKey),
                size: 20,
                color: badge.isUnlocked
                    ? AppColors.cardWhite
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
            if (badge.hasProgress) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: badge.progressRatio,
                  minHeight: 3,
                  backgroundColor: AppColors.slateDivider,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.rewardAmberDark,
                  ),
                ),
              ),
              const SizedBox(height: 4),
            ],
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
                badge.isUnlocked
                    ? 'Buka Detail'
                    : badge.hasProgress
                    ? '🔒 ${badge.progressLabel}'
                    : '🔒 Terkunci',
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
    return BadgeVisualHelper.getBadgeIcon(key);
  }
}
