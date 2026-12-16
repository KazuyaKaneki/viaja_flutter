import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/features/profile/domain/models/admin_curation_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/admin_curation_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/admin_contribution_review_view.dart';
import 'package:viaja_app/features/profile/presentation/views/admin_destination_review_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';
import 'package:viaja_app/features/profile/presentation/widgets/submission_preview_helpers.dart';

/// Admin curation inbox showing pending Destination submissions, Events, and
/// Missions in cleanly segmented tabs.
class AdminCurationQueueView extends ConsumerStatefulWidget {
  final int initialTab;

  const AdminCurationQueueView({super.key, this.initialTab = 0});

  @override
  ConsumerState<AdminCurationQueueView> createState() =>
      _AdminCurationQueueViewState();
}

class _AdminCurationQueueViewState
    extends ConsumerState<AdminCurationQueueView> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, 2);
    Future.microtask(
      () => ref.read(adminCurationViewModelProvider.notifier).load(),
    );
  }

  Future<void> _refresh() =>
      ref.read(adminCurationViewModelProvider.notifier).load();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminCurationViewModelProvider);

    Widget body;
    if (state.isLoading && state.totalPendingCount == 0) {
      body = const Center(child: CircularProgressIndicator());
    } else if (state.errorMessage != null && state.totalPendingCount == 0) {
      body = ContributorMessageView(
        icon: Icons.cloud_off_rounded,
        title: 'Gagal memuat antrean',
        message: state.errorMessage!,
        actionLabel: 'Coba Lagi',
        onAction: _refresh,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: _refresh,
        child: ResponsiveCenter(
          maxWidth: 1120,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              ResponsiveLayout.horizontalPadding(context),
              16,
              ResponsiveLayout.horizontalPadding(context),
              32,
            ),
            children: [
            _buildTabChips(state),
            const SizedBox(height: 16),
            if (_selectedTab == 0)
              _buildDestinationsTab(state.destinationSubmissions)
            else if (_selectedTab == 1)
              _buildEventsTab(state.pendingEvents)
            else
              _buildMissionsTab(state.pendingMissions),
          ],
        ),
        ),
      );
    }

    return ContributorScaffold(
      title: 'Antrean Kurasi',
      requireAdmin: true,
      body: body,
    );
  }

  Widget _buildTabChips(AdminCurationState state) {
    final tabs = [
      (0, 'Destinasi (${state.pendingDestinationsCount})'),
      (1, 'Event (${state.pendingEventsCount})'),
      (2, 'Misi (${state.pendingMissionsCount})'),
    ];
    return Row(
      children: [
        for (final (idx, label) in tabs) ...[
          if (idx > 0) const SizedBox(width: 8),
          Expanded(
            child: ChoiceChip(
              key: ValueKey('admin-queue-tab-$idx'),
              label: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              selected: _selectedTab == idx,
              onSelected: (_) => setState(() => _selectedTab = idx),
              selectedColor: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.2)
                  : AppColors.brandBluePastel,
              labelStyle: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: _selectedTab == idx
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: _selectedTab == idx
                    ? (context.isDarkMode
                          ? context.brandColor
                          : AppColors.brandBlueDark)
                    : context.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDestinationsTab(List<AdminDestinationSubmission> items) {
    if (items.isEmpty) {
      return const ContributorMessageView(
        icon: Icons.verified_outlined,
        title: 'Tidak ada pengajuan destinasi',
        message:
            'Semua pengajuan destinasi baru, perubahan, maupun penghapusan sudah ditinjau.',
      );
    }
    return _responsiveQueueGrid(
      context,
      children: [
        for (final item in items)
          _QueueCard(
            key: ValueKey('admin-submission-card-${item.id}'),
            coverUrl: item.coverImageUrl,
            fallbackIcon: Icons.landscape_rounded,
            title: item.name,
            subtitle: '${item.region} · Oleh ${item.contributorName}',
            badgeLabel: item.shortActionTag,
            metaText: formatRelativeTimeId(item.createdAt),
            onTap: () => AppNav.pushPage(
              context,
              AppRoutes.adminDestinationReview,
              extra: item,
              builder: (_) => AdminDestinationReviewView(submission: item),
            ),
          ),
      ],
    );
  }

  Widget _buildEventsTab(List<AdminPendingEvent> items) {
    if (items.isEmpty) {
      return const ContributorMessageView(
        icon: Icons.event_available_rounded,
        title: 'Tidak ada pengajuan event',
        message: 'Belum ada usulan event baru dari kontributor.',
      );
    }
    return _responsiveQueueGrid(
      context,
      children: [
        for (final item in items)
          _QueueCard(
            key: ValueKey('admin-event-card-${item.id}'),
            coverUrl: item.coverImageUrl,
            fallbackIcon: Icons.calendar_month_rounded,
            title: item.title,
            subtitle:
                '${item.posts.length} pos · Oleh ${item.creatorName}',
            badgeLabel: 'EVENT',
            metaText: formatRelativeTimeId(item.createdAt),
            onTap: () => AppNav.pushPage(
              context,
              AppRoutes.adminContributionReview,
              extra: AdminContributionReviewArgs(event: item),
              builder: (_) => AdminContributionReviewView(event: item),
            ),
          ),
      ],
    );
  }

  Widget _buildMissionsTab(List<AdminPendingMission> items) {
    if (items.isEmpty) {
      return const ContributorMessageView(
        icon: Icons.flag_circle_rounded,
        title: 'Tidak ada pengajuan misi',
        message: 'Belum ada usulan misi baru dari kontributor.',
      );
    }
    return _responsiveQueueGrid(
      context,
      children: [
        for (final item in items)
          _QueueCard(
            key: ValueKey('admin-mission-card-${item.id}'),
            fallbackIcon: Icons.flag_rounded,
            title: item.title,
            subtitle:
                '${item.destinationName} (${item.steps.length} langkah) · Oleh ${item.creatorName}',
            badgeLabel: '+${item.xpReward} XP',
            metaText: formatRelativeTimeId(item.createdAt),
            onTap: () => AppNav.pushPage(
              context,
              AppRoutes.adminContributionReview,
              extra: AdminContributionReviewArgs(mission: item),
              builder: (_) => AdminContributionReviewView(mission: item),
            ),
          ),
      ],
    );
  }

  Widget _responsiveQueueGrid(
    BuildContext context, {
    required List<Widget> children,
  }) {
    if (!ResponsiveLayout.isTabletOrDesktop(context)) {
      return Column(
        children: [
          for (final child in children) ...[child, const SizedBox(height: 10)],
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = ResponsiveLayout.gridColumns(
          context,
          mobile: 1,
          tablet: 2,
          desktop: 3,
        );
        const spacing = 12.0;
        final itemWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}

class _QueueCard extends StatelessWidget {
  final String? coverUrl;
  final IconData fallbackIcon;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final String metaText;
  final VoidCallback onTap;

  const _QueueCard({
    super.key,
    this.coverUrl,
    required this.fallbackIcon,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.metaText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.borderColor),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 64,
                  height: 64,
                  color: context.isDarkMode
                      ? context.brandColor.withValues(alpha: 0.16)
                      : AppColors.brandBluePastel,
                  child: coverUrl != null && coverUrl!.isNotEmpty
                      ? Image(
                          image: destinationImageProvider(coverUrl!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            fallbackIcon,
                            color: context.brandColor,
                            size: 26,
                          ),
                        )
                      : Icon(fallbackIcon, color: context.brandColor, size: 26),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.isDarkMode
                                ? AppColors.rewardAmber.withValues(alpha: 0.16)
                                : AppColors.rewardAmberPastel,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badgeLabel,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: context.isDarkMode
                                  ? AppColors.rewardAmber
                                  : AppColors.rewardAmberText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            metaText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: context.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                color: context.textMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
