import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_gps_manage_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_delete_dialog.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_route_settings_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';

class ContributorMyDestinationsView extends ConsumerStatefulWidget {
  const ContributorMyDestinationsView({super.key});

  @override
  ConsumerState<ContributorMyDestinationsView> createState() =>
      _ContributorMyDestinationsViewState();
}

class _ContributorMyDestinationsViewState
    extends ConsumerState<ContributorMyDestinationsView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildAvatarImage(String path) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) => const Icon(
          Icons.person,
          color: AppColors.brandBlue,
        ),
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (ctx, err, stack) => const Icon(
        Icons.person,
        color: AppColors.brandBlue,
      ),
    );
  }

  Widget _buildDestinationImage(String path, {required double height, double? width}) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        height: height,
        width: width ?? double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) => Container(
          height: height,
          width: width ?? double.infinity,
          color: AppColors.eventNavyStart,
        ),
      );
    }
    return Image.file(
      File(path),
      height: height,
      width: width ?? double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (ctx, err, stack) => Container(
        height: height,
        width: width ?? double.infinity,
        color: AppColors.eventNavyStart,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contributorViewModelProvider);
    final viewModel = ref.read(contributorViewModelProvider.notifier);
    final userProfile = ref.watch(profileViewModelProvider).userProfile;

    final filteredDestinations = state.destinations.where((dest) {
      if (state.selectedDestinationFilter.startsWith('Aktif') &&
          dest.status != ContributorDestinationStatus.active) {
        return false;
      }
      if (state.selectedDestinationFilter.startsWith('Menunggu Kurasi') &&
          dest.status != ContributorDestinationStatus.pending) {
        return false;
      }
      if (state.destinationSearchQuery.isNotEmpty &&
          !dest.title
              .toLowerCase()
              .contains(state.destinationSearchQuery.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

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
          'Destinasi Saya',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ContributorDestinationFormView(),
            ),
          );
        },
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Tambah Destinasi',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        child: Column(
          children: [
            _buildProfileSummaryCard(userProfile),
            const SizedBox(height: 14),
            _buildMetricsGrid(state),
            const SizedBox(height: 16),
            _buildSearchBar(viewModel),
            const SizedBox(height: 12),
            _buildFilterTabs(state, viewModel),
            const SizedBox(height: 16),
            if (filteredDestinations.isEmpty)
              _buildEmptyState()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredDestinations.length,
                separatorBuilder: (ctx, idx) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final dest = filteredDestinations[index];
                  return _buildDestinationCard(dest, viewModel);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSummaryCard(UserProfile profile) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.brandBlue, width: 2),
            ),
            child: ClipOval(
              child: _buildAvatarImage(profile.avatarPath),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      profile.name,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Lv. ${profile.level}',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandBlueDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '@${profile.username} • Kontributor',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Reputasi',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: AppColors.slateTextMuted,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: AppColors.rewardAmber,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '4.92',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(ContributorState state) {
    final totalCount = state.destinations.length;
    final activeCount = state.destinations
        .where((d) => d.status == ContributorDestinationStatus.active)
        .length;
    final pendingCount = state.destinations
        .where((d) => d.status == ContributorDestinationStatus.pending)
        .length;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Total Destinasi',
                value: '$totalCount',
                subtitle: '+2 bln ini',
                subtitleColor: AppColors.successGreenDark,
                icon: Icons.explore_outlined,
                iconColor: AppColors.brandBlue,
                iconBgColor: AppColors.brandBluePastel,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: 'Aktif & Publik',
                value: '$activeCount',
                subtitle: totalCount > 0
                    ? '${((activeCount / totalCount) * 100).toInt()}% rasio'
                    : '100% rasio',
                subtitleColor: AppColors.slateTextMuted,
                icon: Icons.check_circle_outline_rounded,
                iconColor: AppColors.successGreenDark,
                iconBgColor: AppColors.successGreenPastel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Dalam Kurasi',
                value: '$pendingCount',
                subtitle: '1x24 Jam',
                subtitleColor: AppColors.rewardAmberDark,
                icon: Icons.hourglass_top_rounded,
                iconColor: AppColors.rewardAmberDark,
                iconBgColor: AppColors.rewardAmberPastel,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: 'Draf Rute',
                value: '1',
                subtitle: 'Tersimpan',
                subtitleColor: AppColors.slateTextMuted,
                icon: Icons.edit_note_rounded,
                iconColor: AppColors.slateTextMedium,
                iconBgColor: AppColors.slateDivider,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required Color subtitleColor,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: AppColors.slateTextMuted,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: subtitleColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(ContributorViewModel viewModel) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: viewModel.setDestinationSearchQuery,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: AppColors.slateTextDark,
        ),
        decoration: InputDecoration(
          hintText: 'Cari rute atau destinasi...',
          hintStyle: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.slateTextLight,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.slateTextLight,
          ),
          suffixIcon: const Icon(
            Icons.tune_rounded,
            size: 18,
            color: AppColors.slateTextLight,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildFilterTabs(
    ContributorState state,
    ContributorViewModel viewModel,
  ) {
    final totalCount = state.destinations.length;
    final activeCount = state.destinations
        .where((d) => d.status == ContributorDestinationStatus.active)
        .length;
    final pendingCount = state.destinations
        .where((d) => d.status == ContributorDestinationStatus.pending)
        .length;
    final filters = [
      'Semua ($totalCount)',
      'Aktif ($activeCount)',
      'Menunggu Kurasi ($pendingCount)',
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected =
              state.selectedDestinationFilter.split(' ').first ==
                  filter.split(' ').first;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                filter,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.cardWhite
                      : AppColors.slateTextMedium,
                ),
              ),
              selected: isSelected,
              selectedColor: AppColors.brandBlue,
              backgroundColor: AppColors.cardWhite,
              showCheckmark: false,
              side: BorderSide(
                color: isSelected
                    ? AppColors.brandBlue
                    : AppColors.slateBorder,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onSelected: (selected) {
                if (selected) {
                  viewModel.setDestinationFilter(filter);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDestinationCard(
    ContributorDestination dest,
    ContributorViewModel viewModel,
  ) {
    final isPending = dest.status == ContributorDestinationStatus.pending;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slateBorder),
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
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: _buildDestinationImage(
                  dest.imagePath,
                  height: 160,
                ),
              ),
              Container(
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.transparent,
                      AppColors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isPending
                        ? AppColors.rewardAmber
                        : AppColors.successGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPending
                            ? Icons.autorenew_rounded
                            : Icons.check_circle_rounded,
                        size: 12,
                        color: AppColors.cardWhite,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isPending ? 'Menunggu Kurasi' : 'Aktif • Terverifikasi',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite.withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      size: 18,
                      color: AppColors.slateTextDark,
                    ),
                    onPressed: () => _openRouteSettings(dest, viewModel),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: 12,
                right: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        dest.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        dest.region,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dest.title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
                const SizedBox(height: 8),
                if (isPending) ...[
                  if (dest.curationNotice != null)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: AppColors.brandBlue,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              dest.curationNotice!,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.brandBlueDark,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: ElevatedButton.icon(
                            onPressed: () => _showPreviewSheet(dest),
                            icon: const Icon(Icons.visibility_rounded, size: 16),
                            label: Text(
                              'Lihat Pratinjau',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandBlue,
                              foregroundColor: AppColors.cardWhite,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ContributorDestinationFormView(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit_note_rounded, size: 16),
                            label: Text(
                              'Edit Draf',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.slateTextDark,
                              side: const BorderSide(
                                color: AppColors.slateBorder,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.visibility_rounded,
                        size: 14,
                        color: AppColors.brandBlue,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${(dest.viewsCount / 1000).toStringAsFixed(1)}k',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextMedium,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.bookmark_outline_rounded,
                        size: 14,
                        color: AppColors.brandBlue,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${dest.bookmarksCount}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextMedium,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: AppColors.rewardAmber,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${dest.rating} (${dest.reviewsCount})',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: SizedBox(
                          height: 38,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ContributorDestinationFormView(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.edit_rounded,
                              size: 14,
                              color: AppColors.brandBlue,
                            ),
                            label: Text(
                              'Edit Rute',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brandBlue,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.brandBluePastel
                                  .withValues(alpha: 0.3),
                              side: const BorderSide(
                                color: AppColors.brandBluePastel,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 5,
                        child: SizedBox(
                          height: 38,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ContributorGpsManageView(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.my_location_rounded,
                              size: 14,
                              color: AppColors.successGreenDark,
                            ),
                            label: Text(
                              'Titik GPS',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.successGreenDark,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.successGreenPastel
                                  .withValues(alpha: 0.3),
                              side: const BorderSide(
                                color: AppColors.successGreenPastel,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.slateDivider,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.settings_outlined,
                            size: 18,
                            color: AppColors.slateTextMedium,
                          ),
                          onPressed: () => _openRouteSettings(dest, viewModel),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.brandBluePastel,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.landscape_rounded,
              size: 32,
              color: AppColors.brandBlue,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada destinasi ditemukan',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Coba ubah kata kunci pencarian atau filter status.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.slateTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  void _openRouteSettings(
    ContributorDestination dest,
    ContributorViewModel viewModel,
  ) {
    ContributorRouteSettingsSheet.show(
      context,
      destination: dest,
      onManageGps: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ContributorGpsManageView(),
          ),
        );
      },
      onDelete: () {
        ContributorDeleteDialog.show(
          context,
          destination: dest,
          onConfirm: () {
            viewModel.deleteDestination(dest.id);
            if (context.mounted) {
              ProfileDialogs.showSuccess(
                context: context,
                title: 'Destinasi Dihapus',
                message: 'Destinasi ${dest.title} berhasil dihapus permanen.',
              );
            }
          },
        );
      },
    );
  }

  void _showPreviewSheet(ContributorDestination dest) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.slateBorder,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Pratinjau Draf Kurasi',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildDestinationImage(
                  dest.imagePath,
                  height: 140,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                dest.title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${dest.category} • ${dest.region}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.slateTextMuted,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Tutup Pratinjau',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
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
