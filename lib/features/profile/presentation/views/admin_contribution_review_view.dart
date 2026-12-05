import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/data/repositories/badge_remote_repository.dart';
import 'package:viaja_app/features/profile/domain/models/admin_curation_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/admin_curation_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';
import 'package:viaja_app/features/profile/presentation/widgets/submission_preview_helpers.dart';

/// Admin curation detail view for a pending Event OR pending Mission proposal.
class AdminContributionReviewView extends ConsumerStatefulWidget {
  final AdminPendingEvent? event;
  final AdminPendingMission? mission;

  const AdminContributionReviewView({
    super.key,
    this.event,
    this.mission,
  }) : assert(event != null || mission != null);

  @override
  ConsumerState<AdminContributionReviewView> createState() =>
      _AdminContributionReviewViewState();
}

class _AdminContributionReviewViewState
    extends ConsumerState<AdminContributionReviewView> {
  final _notesController = TextEditingController();
  bool _isBusy = false;
  String? _notesError;
  List<ProfileBadge> _missionBadges = const [];
  bool _loadingBadges = false;
  int? _selectedBadgeId;

  @override
  void initState() {
    super.initState();
    if (widget.mission != null) {
      _loadMissionBadges();
    }
  }

  Future<void> _loadMissionBadges() async {
    setState(() => _loadingBadges = true);
    try {
      final badges = await ref
          .read(badgeRemoteRepositoryProvider)
          .fetchMissionBadges();
      if (!mounted) return;
      setState(() {
        _missionBadges = badges;
        _loadingBadges = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingBadges = false);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'K';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _approve() async {
    setState(() {
      _notesError = null;
      _isBusy = true;
    });
    final notes = _notesController.text.trim();
    final notifier = ref.read(adminCurationViewModelProvider.notifier);
    final error = widget.event != null
        ? await notifier.approveEvent(
            widget.event!.id,
            notes: notes.isEmpty ? null : notes,
          )
        : await notifier.approveMission(
            widget.mission!.id,
            notes: notes.isEmpty ? null : notes,
            badgeId: _selectedBadgeId,
          );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (error != null) {
      showContributorSnack(context, error);
      return;
    }
    showContributorSnack(
      context,
      widget.event != null
          ? 'Event disetujui & diterbitkan.'
          : 'Misi disetujui & diterbitkan.',
    );
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop(true);
  }

  Widget _buildMissionBadgeLinkCard() {
    final validBadgeItems = <DropdownMenuItem<int?>>[
      const DropdownMenuItem<int?>(
        value: null,
        child: Text('Tanpa lencana (Cap Paspor saja)'),
      ),
      for (final badge in _missionBadges)
        if (int.tryParse(badge.id.replaceFirst('server-badge-', '')) != null)
          DropdownMenuItem<int?>(
            value: int.parse(badge.id.replaceFirst('server-badge-', '')),
            child: Text(
              badge.xpReward > 0
                  ? '${badge.name} (+${badge.xpReward} XP)'
                  : badge.name,
              overflow: TextOverflow.ellipsis,
            ),
          ),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.workspace_premium_outlined,
                size: 18,
                color: AppColors.brandBlue,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tautkan Lencana Misi (Opsional)',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ),
              if (_loadingBadges)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Biarkan default jika misi cukup mencetak Cap Paspor tanpa lencana khusus.',
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              color: AppColors.slateTextMuted,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<int?>(
            key: const ValueKey('admin-mission-badge-dropdown'),
            initialValue: _selectedBadgeId,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.pageBackground,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
            ),
            items: validBadgeItems,
            onChanged: _isBusy
                ? null
                : (value) => setState(() => _selectedBadgeId = value),
          ),
        ],
      ),
    );
  }

  Future<void> _reject() async {
    final notes = _notesController.text.trim();
    if (notes.isEmpty) {
      setState(() => _notesError = 'Catatan wajib diisi saat menolak usulan.');
      return;
    }
    setState(() {
      _notesError = null;
      _isBusy = true;
    });
    final notifier = ref.read(adminCurationViewModelProvider.notifier);
    final error = widget.event != null
        ? await notifier.rejectEvent(widget.event!.id, notes: notes)
        : await notifier.rejectMission(widget.mission!.id, notes: notes);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (error != null) {
      showContributorSnack(context, error);
      return;
    }
    showContributorSnack(context, 'Usulan ditolak dan kontributor diberi tahu.');
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final mission = widget.mission;
    final isEvent = event != null;
    final creatorName = isEvent ? event.creatorName : mission!.creatorName;
    final createdAt = isEvent ? event.createdAt : mission!.createdAt;
    final title = isEvent ? event.title : mission!.title;
    final description = isEvent ? event.description : mission!.description;

    return ContributorScaffold(
      title: isEvent ? 'Kurasi Event' : 'Kurasi Misi',
      requireAdmin: true,
      bottomBar: AdminReviewBottomBar(
        isBusy: _isBusy,
        onReject: _reject,
        onApprove: _approve,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          ResponsiveLayout.horizontalPadding(context),
          16,
          ResponsiveLayout.horizontalPadding(context),
          28,
        ),
        child: ResponsiveCenter(
          maxWidth: 960,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminContributorStrip(
              initials: _initials(creatorName),
              contributorName: creatorName,
              metaText: formatRelativeTimeId(createdAt),
              actionBadgeLabel: isEvent ? 'EVENT' : 'MISI',
            ),
            if (isEvent && event.coverImageUrl != null) ...[
              const SizedBox(height: 14),
              SubmissionHeroPhoto(imageUrl: event.coverImageUrl),
            ],
            const SizedBox(height: 14),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.slateTextDark,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 12),
            if (isEvent)
              SubmissionSpecCard(
                title: 'DETAIL EVENT',
                rows: [
                  (
                    label: 'Mulai',
                    value: formatSubmissionDate(event.startTime),
                  ),
                  (
                    label: 'Berakhir',
                    value: formatSubmissionDate(event.endTime),
                  ),
                  (label: 'Jumlah Pos', value: '${event.posts.length} pos'),
                  if (event.grandPrizeName != null &&
                      event.grandPrizeName!.isNotEmpty)
                    (label: 'Hadiah Utama', value: event.grandPrizeName!),
                ],
              )
            else
              SubmissionSpecCard(
                title: 'DETAIL MISI',
                rows: [
                  (
                    label: 'Destinasi',
                    value: '${mission!.destinationName} (${mission.destinationRegion})',
                  ),
                  (label: 'Tingkat Kesulitan', value: mission.difficulty),
                  (
                    label: 'Estimasi Durasi',
                    value: '${mission.estimatedDurationMins} menit',
                  ),
                  (label: 'Total Hadiah XP', value: '+${mission.xpReward} XP'),
                  (label: 'Jumlah Waypoint', value: '${mission.steps.length} langkah'),
                ],
              ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Deskripsi',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.slateTextMedium,
                  height: 1.5,
                ),
              ),
            ],
            if (isEvent && event.posts.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Daftar Pos Event (${event.posts.length})',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < event.posts.length; i++) ...[
                _DetailStepTile(
                  number: i + 1,
                  title: event.posts[i].destinationName,
                  subtitle: 'Clue: ${event.posts[i].keyClue}',
                  trailing: '+${event.posts[i].points} poin',
                ),
                const SizedBox(height: 8),
              ],
            ],
            if (!isEvent && mission!.steps.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Daftar Waypoint (${mission.steps.length})',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 8),
              for (final step in mission.steps) ...[
                _DetailStepTile(
                  number: step.order,
                  title: '${step.title} (${step.type.toUpperCase()})',
                  subtitle: [
                    if (step.locationDescription != null)
                      step.locationDescription!,
                    if (step.targetTitle != null) 'Target: ${step.targetTitle}',
                    'Radius ${step.geofenceRadiusMeters} m',
                  ].join(' · '),
                  trailing: '+${step.xpReward} XP',
                ),
                const SizedBox(height: 8),
              ],
            ],
            if (!isEvent) ...[
              const SizedBox(height: 16),
              _buildMissionBadgeLinkCard(),
            ],
            const SizedBox(height: 16),
            AdminReviewNotesCard(
              controller: _notesController,
              errorText: _notesError,
              onChanged: (_) {
                if (_notesError != null) setState(() => _notesError = null);
              },
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _DetailStepTile extends StatelessWidget {
  final int number;
  final String title;
  final String subtitle;
  final String trailing;

  const _DetailStepTile({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: AppColors.brandBluePastel,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              '$number',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.brandBlueDark,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextDark,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            trailing,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.brandBlue,
            ),
          ),
        ],
      ),
    );
  }
}
