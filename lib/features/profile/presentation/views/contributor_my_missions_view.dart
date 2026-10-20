import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_add_mission_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';

class ContributorMyMissionsView extends ConsumerStatefulWidget {
  const ContributorMyMissionsView({super.key});

  @override
  ConsumerState<ContributorMyMissionsView> createState() =>
      _ContributorMyMissionsViewState();
}

class _ContributorMyMissionsViewState
    extends ConsumerState<ContributorMyMissionsView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contributorViewModelProvider);
    final viewModel = ref.read(contributorViewModelProvider.notifier);

    final filteredMissions = state.missions.where((m) {
      if (state.selectedMissionFilter.startsWith('Perlu Verifikasi') &&
          (m.isApproved || m.isRejected)) {
        return false;
      }
      if (state.selectedMissionFilter.startsWith('✓ Selesai') &&
          !m.isApproved) {
        return false;
      }
      if (state.missionSearchQuery.isNotEmpty) {
        final query = state.missionSearchQuery.toLowerCase();
        final matchesTitle = m.title.toLowerCase().contains(query);
        final matchesUser = m.explorerUsername.toLowerCase().contains(query) ||
            m.explorerName.toLowerCase().contains(query);
        if (!matchesTitle && !matchesUser) return false;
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
          'Misi & Tantangan Jelajah',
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
              builder: (context) => const ContributorAddMissionView(),
            ),
          );
        },
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Tambah Misi',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          children: [
            _buildStatsCards(state),
            const SizedBox(height: 16),
            _buildFilterTabs(state, viewModel),
            const SizedBox(height: 12),
            _buildSearchBar(viewModel),
            const SizedBox(height: 16),
            if (filteredMissions.isEmpty)
              _buildEmptyState()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredMissions.length,
                separatorBuilder: (ctx, idx) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final mission = filteredMissions[index];
                  return _buildMissionCard(mission, viewModel);
                },
              ),
            const SizedBox(height: 20),
            _buildBottomNotice(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards(ContributorState state) {
    final pendingCount =
        state.missions.where((m) => !m.isApproved && !m.isRejected).length;

    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            value: '${state.missions.length + 2}',
            label: 'Total Misi',
            icon: Icons.emoji_events_rounded,
            iconColor: AppColors.rewardAmberDark,
            iconBgColor: AppColors.rewardAmberPastel,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatItem(
            value: '$pendingCount',
            label: 'Perlu Validasi',
            icon: Icons.history_rounded,
            iconColor: AppColors.rewardAmberDark,
            iconBgColor: AppColors.rewardAmberPastel,
            showDot: pendingCount > 0,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatItem(
            value: '128',
            label: 'Explorer Lulus',
            icon: Icons.check_circle_rounded,
            iconColor: AppColors.successGreenDark,
            iconBgColor: AppColors.successGreenPastel,
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    bool showDot = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              if (showDot)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.streakOrange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: AppColors.slateTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs(
    ContributorState state,
    ContributorViewModel viewModel,
  ) {
    final filters = [
      'Perlu Verifikasi (4)',
      'Semua Misi (6)',
      '✓ Selesai / Terverifikasi',
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = state.selectedMissionFilter == filter;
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
                color: isSelected ? AppColors.brandBlue : AppColors.slateBorder,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onSelected: (selected) {
                if (selected) {
                  viewModel.setMissionFilter(filter);
                }
              },
            ),
          );
        }).toList(),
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
        onChanged: viewModel.setMissionSearchQuery,
        style: GoogleFonts.poppins(fontSize: 12),
        decoration: InputDecoration(
          hintText: 'Cari judul misi atau @username explorer...',
          hintStyle: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.slateTextLight,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.slateTextLight,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildMissionCard(
    ContributorMissionVerification mission,
    ContributorViewModel viewModel,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.rewardAmberPastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      size: 12,
                      color: AppColors.rewardAmberDark,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      mission.missionNumber,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.rewardAmberDark,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.infoCyanPastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.military_tech_rounded,
                      size: 12,
                      color: AppColors.infoCyanDark,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${mission.rewardXp} XP & ${mission.badgeReward}',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.infoCyanText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            mission.title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.pageBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: AppColors.brandBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    mission.requirement,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.slateTextMedium,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.slateBorder),
            ),
            child: Row(
              children: [
                ClipOval(
                  child: Image.asset(
                    mission.explorerAvatar,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => Container(
                      width: 40,
                      height: 40,
                      color: AppColors.brandBluePastel,
                      child: const Icon(
                        Icons.person,
                        color: AppColors.brandBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mission.explorerName,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextDark,
                        ),
                      ),
                      Text(
                        mission.explorerUsername,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.brandBlue,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 11,
                            color: AppColors.slateTextLight,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            mission.timeAgo,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: AppColors.slateTextLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _showPhotoPreview(mission.proofPhotoPath),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          mission.proofPhotoPath,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => Container(
                            width: 52,
                            height: 52,
                            color: AppColors.eventNavyStart,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.black.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.search_rounded,
                            color: AppColors.cardWhite,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (mission.isApproved)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.successGreenPastel,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                '✓ Terverifikasi & Badge Terkirim',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.successGreenDark,
                ),
              ),
            )
          else if (mission.isRejected)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.errorRedPastel,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                '✕ Ditolak',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.badgeRed,
                ),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  flex: 7,
                  child: SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: () {
                        viewModel.approveMission(mission.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.successGreenDark,
                            content: Text(
                              'Misi disetujui! Lencana & XP dikirim ke ${mission.explorerName}.',
                              style: GoogleFonts.poppins(
                                color: AppColors.cardWhite,
                              ),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.successGreen,
                        foregroundColor: AppColors.cardWhite,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        '✓ Setujui & Kirim Badge',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: () {
                        viewModel.rejectMission(mission.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.badgeRed,
                            content: Text(
                              'Pengajuan ${mission.explorerName} ditolak.',
                              style: GoogleFonts.poppins(
                                color: AppColors.cardWhite,
                              ),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.errorRedPastel,
                        foregroundColor: AppColors.badgeRed,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        '✕ Tolak',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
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

  Widget _buildBottomNotice() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.infoCyanPastel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.infoCyanPastel),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            size: 18,
            color: AppColors.infoCyanDark,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Persetujuan misi otomatis menyinkronkan e-sertifikat, stamp digital, dan lencana petualang Viaja! secara realtime ke akun explorer.',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: AppColors.infoCyanText,
                height: 1.4,
              ),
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
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.brandBluePastel,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.done_all_rounded,
              size: 32,
              color: AppColors.brandBlue,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Tidak ada misi yang cocok',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Seluruh pengajuan verifikasi telah selesai diproses.',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.slateTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  void _showPhotoPreview(String path) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () => Navigator.of(ctx).pop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.cardWhite,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: path.startsWith('assets/')
                  ? Image.asset(
                      path,
                      fit: BoxFit.contain,
                    )
                  : Image.file(
                      File(path),
                      fit: BoxFit.contain,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
