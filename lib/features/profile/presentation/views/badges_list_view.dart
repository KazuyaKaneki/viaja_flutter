import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/mission_history/presentation/views/mission_history_view.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_style.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_style_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_trail_section.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/features/profile/data/repositories/badge_remote_repository.dart';

class _BadgeCategoryConfig {
  final BadgeCategory category;
  final String filterLabel;
  final String sectionTitle;
  final IconData icon;

  const _BadgeCategoryConfig({
    required this.category,
    required this.filterLabel,
    required this.sectionTitle,
    required this.icon,
  });
}

List<ProfileBadge> filterBadgesByStatus(
  List<ProfileBadge> badges,
  String statusFilter, {
  String searchQuery = '',
}) {
  final q = searchQuery.trim().toLowerCase();
  return badges.where((b) {
    if (statusFilter == 'Terbuka' && !b.isUnlocked) return false;
    if (statusFilter == 'Terkunci' && b.isUnlocked) return false;
    if (statusFilter == 'Baru' && !b.isNew) return false;
    if (q.isNotEmpty) {
      final matches =
          b.name.toLowerCase().contains(q) ||
          b.description.toLowerCase().contains(q);
      if (!matches) return false;
    }
    return true;
  }).toList();
}

class BadgesListView extends ConsumerStatefulWidget {
  const BadgesListView({super.key});

  @override
  ConsumerState<BadgesListView> createState() => _BadgesListViewState();
}

class _BadgesListViewState extends ConsumerState<BadgesListView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static const List<_BadgeCategoryConfig> _categories = [
    _BadgeCategoryConfig(
      category: BadgeCategory.mission,
      filterLabel: 'Misi',
      sectionTitle: 'Lencana Misi',
      icon: Icons.flag_rounded,
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.rareAndEvent,
      filterLabel: 'Langka & Event',
      sectionTitle: 'Lencana Langka & Event',
      icon: Icons.star_rounded,
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.unesco,
      filterLabel: 'UNESCO',
      sectionTitle: 'Situs Warisan Dunia (UNESCO)',
      icon: Icons.public_rounded,
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.volcanic,
      filterLabel: 'Vulkanik',
      sectionTitle: 'Penakluk Puncak & Vulkanik',
      icon: Icons.volcano_rounded,
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.marine,
      filterLabel: 'Bahari',
      sectionTitle: 'Jelajah Bahari Nusantara',
      icon: Icons.waves_rounded,
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.regional,
      filterLabel: 'Wilayah',
      sectionTitle: 'Penjelajah Wilayah',
      icon: Icons.explore_rounded,
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.streak,
      filterLabel: 'Streak',
      sectionTitle: 'Penjaga Api Streak',
      icon: Icons.local_fire_department_rounded,
    ),
    _BadgeCategoryConfig(
      category: BadgeCategory.distance,
      filterLabel: 'Jarak Tempuh',
      sectionTitle: 'Jarak Tempuh',
      icon: Icons.hiking_rounded,
    ),
  ];

  static String _statusTag(BadgeCategoryStats stats) {
    if (stats.total > 0 && stats.unlocked == stats.total) {
      return '${stats.unlocked} Terbuka';
    }
    return '${stats.unlocked}/${stats.total} Terbuka';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileViewModelProvider);
    final viewModel = ref.read(profileViewModelProvider.notifier);
    final collection = state.badgeCollectionStats(BadgeCategory.all);
    final isExplorer = ref.watch(profileStyleProvider) == ProfileStyle.explorer;
    void openHistory() => AppNav.push(
      context,
      AppRoutes.missionHistory,
      builder: (_) => const MissionHistoryView(),
    );

    return Scaffold(
      backgroundColor: context.pageBg,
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
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(serverBadgesProvider.notifier).refresh();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveLayout.horizontalPadding(context),
          vertical: 16,
        ),
        child: ResponsiveCenter(
          maxWidth: 1120,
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
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${collection.unlocked} dari ${collection.total} Lencana Terbuka',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: context.textMuted,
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
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: context.brandColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.filter_list_rounded,
                          size: 14,
                          color: context.brandColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          state.selectedBadgeStatusFilter == 'Semua'
                              ? 'Filter'
                              : state.selectedBadgeStatusFilter,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: context.brandColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              style: GoogleFonts.poppins(fontSize: 13, color: context.textPrimary),
              decoration: InputDecoration(
                hintText: 'Cari nama atau deskripsi lencana…',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: context.textSecondary,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: context.textSecondary,
                ),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: context.textSecondary,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
                filled: true,
                fillColor: context.cardBg,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: context.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: context.borderColor),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterPill(
                    label: 'Semua (${collection.total})',
                    category: BadgeCategory.all,
                    current: state.selectedBadgeCategory,
                    onTap: () =>
                        viewModel.setSelectedBadgeCategory(BadgeCategory.all),
                  ),
                  for (final config in _categories) ...[
                    const SizedBox(width: 8),
                    _buildFilterPill(
                      label:
                          '${config.filterLabel} (${state.badgeCollectionStats(config.category).total})',
                      category: config.category,
                      current: state.selectedBadgeCategory,
                      onTap: () =>
                          viewModel.setSelectedBadgeCategory(config.category),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            for (final config in _categories)
              if (state.selectedBadgeCategory == BadgeCategory.all ||
                  state.selectedBadgeCategory == config.category) ...[
                if (config.category == BadgeCategory.mission &&
                    _searchQuery.trim().isEmpty &&
                    filterBadgesByStatus(
                      state.badgesInCategory(config.category),
                      state.selectedBadgeStatusFilter,
                    ).isEmpty)
                  _buildMissionPassportEmptyCard(openHistory)
                else
                  isExplorer
                      ? BadgeTrailSection(
                          key: ValueKey('badge-trail-${config.category.name}'),
                          title: config.sectionTitle,
                          icon: config.icon,
                          statusTag: _statusTag(
                            state.listedBadgeStats(config.category),
                          ),
                          badges: filterBadgesByStatus(
                            state.badgesInCategory(config.category),
                            state.selectedBadgeStatusFilter,
                            searchQuery: _searchQuery,
                          ),
                          onBadgeTap: (badge) =>
                              BadgeDetailSheet.show(context, badge),
                          linkLabel: config.category == BadgeCategory.mission
                              ? 'Riwayat Misi →'
                              : null,
                          onLink: openHistory,
                        )
                      : _buildCategorySection(
                          context,
                          title: config.sectionTitle,
                          icon: config.icon,
                          statusTag: _statusTag(
                            state.listedBadgeStats(config.category),
                          ),
                          statusFilter: state.selectedBadgeStatusFilter,
                          badges: filterBadgesByStatus(
                            state.badgesInCategory(config.category),
                            'Semua',
                            searchQuery: _searchQuery,
                          ),
                          onLink: config.category == BadgeCategory.mission
                              ? openHistory
                              : null,
                        ),
              ],
            const SizedBox(height: 40),
          ],
        ),
        ),
      ),
      ),
    );
  }

  Widget _buildMissionPassportEmptyCard(VoidCallback openHistory) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Container(
        key: const ValueKey('mission-badge-empty-passport-card'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: context.isDarkMode
                ? context.brandColor.withValues(alpha: 0.35)
                : AppColors.brandBluePastel,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? context.brandColor.withValues(alpha: 0.16)
                        : AppColors.brandBluePastel,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.flag_rounded,
                    size: 18,
                    color: context.brandColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Lencana Misi',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Misi standar mencetak Cap Paspor di Riwayat Misi; Lencana Misi resmi yang ditautkan oleh Admin akan muncul di sini.',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: context.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: openHistory,
                style: TextButton.styleFrom(
                  foregroundColor: context.brandColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                ),
                child: const Text(
                  'Lihat Riwayat Misi →',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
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
          color: isSelected ? AppColors.brandBlue : context.dividerColor,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.cardWhite : context.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String statusTag,
    required String statusFilter,
    required List<ProfileBadge> badges,
    VoidCallback? onLink,
  }) {
    final filtered = filterBadgesByStatus(badges, statusFilter);

    if (filtered.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 16, color: context.brandColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? context.brandColor.withValues(alpha: 0.16)
                      : AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusTag,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: context.isDarkMode
                        ? context.brandColor
                        : AppColors.brandBlueDark,
                  ),
                ),
              ),
            ],
          ),
          if (onLink != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const ValueKey('badge-mission-history-link'),
                onPressed: onLink,
                child: Text(
                  'Lihat Riwayat Misi →',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: context.brandColor,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: ResponsiveLayout.gridColumns(
                context,
                mobile: 3,
                tablet: 4,
                desktop: 6,
              ),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio:
                  ResponsiveLayout.isTabletOrDesktop(context) ? 0.68 : 0.58,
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
          color: context.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: badge.isNew
                ? AppColors.rewardAmberBorder
                : badge.isUnlocked
                ? (context.isDarkMode
                      ? context.brandColor.withValues(alpha: 0.35)
                      : AppColors.brandBluePastel)
                : context.dividerColor,
          ),
          boxShadow: context.isDarkMode
              ? null
              : const [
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
                  Icon(
                    Icons.lock_rounded,
                    size: 14,
                    color: context.textMuted,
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
                color: badge.isUnlocked ? null : context.dividerColor,
              ),
              child: Icon(
                _getBadgeIcon(badge.iconKey),
                size: 20,
                color: badge.isUnlocked
                    ? AppColors.cardWhite
                    : context.textMuted,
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
                    ? context.textPrimary
                    : context.textMuted,
              ),
            ),
            Text(
              badge.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 9,
                color: context.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? AppColors.rewardAmber.withValues(alpha: 0.16)
                    : AppColors.rewardAmberPastel,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '+${badge.xpReward} XP',
                style: GoogleFonts.poppins(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: context.isDarkMode
                      ? AppColors.rewardAmber
                      : AppColors.rewardAmberText,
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
                  backgroundColor: context.dividerColor,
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
                    ? (context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel)
                    : context.subtleBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge.isUnlocked
                    ? 'Buka Detail'
                    : badge.hasProgress
                    ? badge.progressLabel
                    : 'Terkunci',
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: badge.isUnlocked
                      ? (context.isDarkMode
                            ? context.brandColor
                            : AppColors.brandBlueDark)
                      : context.textMuted,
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
