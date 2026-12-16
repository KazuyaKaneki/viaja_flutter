import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_add_mission_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';

/// The contributor's mission proposals and published missions.
class ContributorMyMissionsView extends ConsumerStatefulWidget {
  const ContributorMyMissionsView({super.key});

  @override
  ConsumerState<ContributorMyMissionsView> createState() =>
      _ContributorMyMissionsViewState();
}

class _ContributorMyMissionsViewState
    extends ConsumerState<ContributorMyMissionsView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  ContributionStatus? _statusFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openForm(BuildContext context, {ContributorMission? mission}) {
    AppNav.pushPage(
      context,
      AppRoutes.contributorMissionForm,
      extra: mission,
      builder: (_) => ContributorAddMissionView(mission: mission),
    );
  }

  Future<void> _delete(
    BuildContext context,
    ContributorMission mission,
  ) async {
    final confirmed = await confirmContributorAction(
      context,
      title: 'Hapus misi?',
      message: mission.status == ContributionStatus.published
          ? '${mission.title} tidak akan tampil lagi untuk penjelajah.'
          : 'Usulan ${mission.title} dihapus dan tidak ditinjau admin.',
      confirmLabel: 'Hapus',
    );
    if (!confirmed || !context.mounted) return;
    final error = await ref
        .read(contributorViewModelProvider.notifier)
        .deleteMission(mission.id);
    if (!context.mounted) return;
    showContributorSnack(context, error ?? 'Misi dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contributorViewModelProvider);
    final allMissions = state.missions;
    final q = _searchQuery.trim().toLowerCase();
    final missions = allMissions
        .where((m) {
          if (_statusFilter != null && m.status != _statusFilter) return false;
          if (q.isNotEmpty) {
            final matches =
                m.title.toLowerCase().contains(q) ||
                m.description.toLowerCase().contains(q);
            if (!matches) return false;
          }
          return true;
        })
        .toList(growable: false);

    Widget body;
    if (state.isLoading && allMissions.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (state.errorMessage != null && allMissions.isEmpty) {
      body = ContributorMessageView(
        icon: Icons.cloud_off_rounded,
        title: 'Gagal memuat misi',
        message: state.errorMessage!,
        actionLabel: 'Coba Lagi',
        onAction: () => ref.read(contributorViewModelProvider.notifier).load(),
      );
    } else if (allMissions.isEmpty) {
      body = const ContributorMessageView(
        icon: Icons.emoji_events_outlined,
        title: 'Belum ada misi',
        message:
            'Buat misi dengan langkah check-in GPS di sekitar destinasi. '
            'Admin meninjaunya sebelum tampil.',
      );
    } else {
      body = Column(
        children: [
          ResponsiveCenter(
            maxWidth: 1120,
            padding: EdgeInsets.fromLTRB(
              ResponsiveLayout.horizontalPadding(context),
              12,
              ResponsiveLayout.horizontalPadding(context),
              4,
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: GoogleFonts.poppins(fontSize: 13, color: context.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Cari judul atau deskripsi misi…',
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
                      vertical: 10,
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
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final entry
                          in <(String, ContributionStatus?)>[
                            ('Semua', null),
                            ('Terbit', ContributionStatus.published),
                            ('Menunggu', ContributionStatus.pending),
                            ('Ditolak', ContributionStatus.rejected),
                          ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(entry.$1),
                            selected: _statusFilter == entry.$2,
                            onSelected: (_) =>
                                setState(() => _statusFilter = entry.$2),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: missions.isEmpty
                ? const ContributorMessageView(
                    icon: Icons.search_off_rounded,
                    title: 'Misi tidak ditemukan',
                    message: 'Coba ubah kata kunci pencarian atau filter status.',
                  )
                : RefreshIndicator(
        onRefresh: () => ref.read(contributorViewModelProvider.notifier).load(),
        child: ResponsiveCenter(
          maxWidth: 1120,
          child: ResponsiveLayout.isTabletOrDesktop(context)
              ? SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    ResponsiveLayout.horizontalPadding(context),
                    16,
                    ResponsiveLayout.horizontalPadding(context),
                    96,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = ResponsiveLayout.gridColumns(
                        context,
                        mobile: 1,
                        tablet: 2,
                        desktop: 3,
                      );
                      const spacing = 12.0;
                      final itemWidth =
                          (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final mission in missions)
                            SizedBox(
                              width: itemWidth,
                              child: _MissionCard(
                                mission: mission,
                                onEdit: mission.status.isEditable
                                    ? () => _openForm(context, mission: mission)
                                    : null,
                                onDelete:
                                    (mission.status !=
                                            ContributionStatus.published ||
                                        mission.totalCompletions == 0)
                                    ? () => _delete(context, mission)
                                    : null,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: missions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final mission = missions[index];
                    final canDelete =
                        mission.status != ContributionStatus.published ||
                        mission.totalCompletions == 0;
                    return _MissionCard(
                      mission: mission,
                      onEdit: mission.status.isEditable
                          ? () => _openForm(context, mission: mission)
                          : null,
                      onDelete: canDelete
                          ? () => _delete(context, mission)
                          : null,
                    );
                  },
                ),
        ),
      ),
      ),
        ],
      );
    }

    return ContributorScaffold(
      title: 'Misi Saya',
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('mission-add-button'),
        onPressed: () => _openForm(context),
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Ajukan Misi',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  final ContributorMission mission;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _MissionCard({required this.mission, this.onEdit, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final plaques = mission.steps.where((s) => s.hasPlaque).length;
    return Container(
      key: ValueKey('contributor-mission-${mission.id}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  mission.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ContributorStatusChip.forContribution(mission.status),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            mission.destinationName,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            [
              mission.difficulty.label,
              '± ${mission.durationMinutes} menit',
              '${mission.steps.length} langkah',
              if (plaques > 0) '$plaques plakat',
              '${mission.xpReward} XP',
            ].join(' · '),
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: context.textSecondary,
            ),
          ),
          if (mission.status == ContributionStatus.published)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${mission.totalCompletions} penjelajah menyelesaikan',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: context.textSecondary,
                ),
              ),
            ),
          if (mission.reviewNotes != null) ...[
            const SizedBox(height: 10),
            ContributorReviewNote(note: mission.reviewNotes!),
          ],
          if (onEdit != null || onDelete != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (onEdit != null)
                    OutlinedButton.icon(
                      key: ValueKey('mission-edit-${mission.id}'),
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_rounded, size: 16),
                      label: Text(
                        mission.status == ContributionStatus.rejected
                            ? 'Perbaiki & Kirim Ulang'
                            : 'Ubah Usulan',
                      ),
                    ),
                  if (onDelete != null)
                    TextButton.icon(
                      key: ValueKey('mission-delete-${mission.id}'),
                      onPressed: onDelete,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: AppColors.badgeRed,
                      ),
                      label: const Text(
                        'Hapus',
                        style: TextStyle(color: AppColors.badgeRed),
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
