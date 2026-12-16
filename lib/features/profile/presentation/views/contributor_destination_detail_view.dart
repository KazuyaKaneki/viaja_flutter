import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';
import 'package:viaja_app/features/profile/presentation/widgets/submission_preview_helpers.dart';

/// Full preview of a contributor's destination or pending submission,
/// allowing inspection of every detail and quick re-editing or withdrawal.
class ContributorDestinationDetailView extends ConsumerStatefulWidget {
  final ContributorDestinationEntry initialEntry;

  const ContributorDestinationDetailView({
    super.key,
    required this.initialEntry,
  });

  @override
  ConsumerState<ContributorDestinationDetailView> createState() =>
      _ContributorDestinationDetailViewState();
}

class _ContributorDestinationDetailViewState
    extends ConsumerState<ContributorDestinationDetailView> {
  bool _isBusy = false;

  ContributorDestinationEntry _resolveEntry(ContributorState state) {
    for (final item in state.destinations.entries) {
      if (item.key == widget.initialEntry.key) return item;
    }
    return widget.initialEntry;
  }

  static double? _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('${value ?? ''}'.trim());
  }

  static int? _parseInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse('${value ?? ''}'.trim());
  }

  String _categoryLabel(
    ContributorDestinationEntry entry,
    List<DestinationCategory> categories,
  ) {
    final raw = entry.fields['category'];
    if (raw is Map && raw['name'] != null) {
      final text = raw['name'].toString().trim();
      if (text.isNotEmpty) return text;
    }
    final catId = _parseInt(entry.fields['category_id']);
    if (catId != null) {
      for (final c in categories) {
        if (c.id == catId) return c.name;
      }
    }
    return 'Destinasi Wisata';
  }

  Future<void> _withdraw(ContributorDestinationEntry entry) async {
    final submissionId = entry.submissionId;
    if (submissionId == null) return;
    final confirmed = await confirmContributorAction(
      context,
      title: 'Tarik pengajuan?',
      message:
          'Pengajuan "${entry.name}" dibatalkan dan tidak akan ditinjau admin.',
      confirmLabel: 'Ya, Tarik',
    );
    if (!confirmed || !mounted) return;
    setState(() => _isBusy = true);
    final error = await ref
        .read(contributorViewModelProvider.notifier)
        .withdrawSubmission(submissionId);
    if (!mounted) return;
    setState(() => _isBusy = false);
    showContributorSnack(context, error ?? 'Pengajuan berhasil ditarik.');
    if (error == null) AppNav.maybePop(context);
  }

  Future<void> _openEdit(ContributorDestinationEntry entry) async {
    await AppNav.pushPage(
      context,
      AppRoutes.contributorDestinationForm,
      extra: entry,
      builder: (_) => ContributorDestinationFormView(entry: entry),
    );
  }

  Future<void> _proposeRemoval(ContributorDestinationEntry entry) async {
    final destId = entry.destinationId;
    if (destId == null) return;
    final confirmed = await confirmContributorAction(
      context,
      title: 'Ajukan penghapusan?',
      message:
          '${entry.name} tetap tampil sampai admin menyetujui penghapusan.',
      confirmLabel: 'Ajukan Hapus',
    );
    if (!confirmed || !mounted) return;
    setState(() => _isBusy = true);
    final error = await ref
        .read(contributorViewModelProvider.notifier)
        .proposeDestinationRemoval(destId);
    if (!mounted) return;
    setState(() => _isBusy = false);
    showContributorSnack(
      context,
      error ?? 'Pengajuan penghapusan dikirim ke admin.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contributorViewModelProvider);
    final entry = _resolveEntry(state);
    final info = entry.info;
    final galleryUrls = extractGalleryUrls(entry.fields);
    final totalPhotos =
        (entry.coverImageUrl != null && entry.coverImageUrl!.isNotEmpty
            ? 1
            : 0) +
        galleryUrls.length;
    final lat = _parseDouble(entry.fields['latitude']);
    final lng = _parseDouble(entry.fields['longitude']);
    final checkInLat = _parseDouble(entry.fields['checkin_latitude']) ?? lat;
    final checkInLng = _parseDouble(entry.fields['checkin_longitude']) ?? lng;
    final radiusM = _parseInt(entry.fields['checkin_radius_m']) ?? 100;
    final checkInLabel = entry.fields['checkin_label']?.toString().trim();
    final description = entry.fields['description']?.toString().trim();
    final categoryName = _categoryLabel(entry, state.categories);
    final address = entry.fields['address']?.toString().trim() ?? '';
    final xpReward = _parseInt(entry.fields['xp_reward']) ?? 150;

    return ContributorScaffold(
      title: 'Detail Pengajuan',
      bottomBar: _buildBottomBar(entry),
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
            SubmissionHeroPhoto(
              imageUrl: entry.coverImageUrl,
              photoCount: totalPhotos,
              topBadge: ContributorStatusChip.forDestination(entry.status),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.name,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${entry.region} · $categoryName',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: context.textSecondary,
                        ),
                      ),
                      if (address.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          address,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? AppColors.rewardAmber.withValues(alpha: 0.16)
                        : AppColors.rewardAmberPastel,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '+$xpReward XP',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.isDarkMode
                          ? AppColors.rewardAmber
                          : AppColors.rewardAmberText,
                    ),
                  ),
                ),
              ],
            ),
            if (entry.reviewNotes != null) ...[
              const SizedBox(height: 14),
              ContributorReviewNote(
                note: entry.reviewNotes!,
                isRejection: entry.status == DestinationEntryStatus.rejected,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _FactTile(
                    icon: Icons.schedule_rounded,
                    label: 'Jam Buka',
                    value: formatOpeningHoursSummary(info),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _FactTile(
                    icon: Icons.confirmation_number_outlined,
                    label: 'Tiket Masuk',
                    value: formatTicketPriceSummary(info),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.12)
                    : const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: context.isDarkMode
                      ? context.brandColor.withValues(alpha: 0.35)
                      : const Color(0xFFBAE6FD),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.my_location_rounded,
                      size: 20,
                      color: context.brandColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Titik Lokasi & Radius Check-in',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            formatCoordinatesSummary(checkInLat, checkInLng),
                            if (checkInLabel != null && checkInLabel.isNotEmpty)
                              checkInLabel,
                          ].join(' · '),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: context.isDarkMode
                            ? context.brandColor.withValues(alpha: 0.35)
                            : const Color(0xFFBAE6FD),
                      ),
                    ),
                    child: Text(
                      'Radius $radiusM m',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: context.isDarkMode
                            ? context.brandColor
                            : AppColors.brandBlueDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Tentang Destinasi',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              (description != null && description.isNotEmpty)
                  ? description
                  : 'Belum ada deskripsi yang ditulis untuk destinasi ini.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: context.textSecondary,
                height: 1.55,
              ),
            ),
            if (info.safetyRules.isNotEmpty) ...[
              const SizedBox(height: 16),
              SubmissionSpecCard(
                title: 'ATURAN & KELENGKAPAN',
                rows: [
                  (
                    label: 'Aturan Keselamatan',
                    value: '${info.safetyRules.length} poin tercatat',
                  ),
                  if (info.emergencyContact != null &&
                      info.emergencyContact!.isNotEmpty)
                    (label: 'Kontak Darurat', value: info.emergencyContact!),
                  if (info.bestTime != null && info.bestTime!.isNotEmpty)
                    (label: 'Waktu Terbaik', value: info.bestTime!),
                ],
              ),
            ],
            if (galleryUrls.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'Foto Galeri (${galleryUrls.length})',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 82,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: galleryUrls.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (_, index) => ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 112,
                      child: Image(
                        image: destinationImageProvider(galleryUrls[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: entry.status.isPending
                    ? (context.isDarkMode
                          ? AppColors.rewardAmber.withValues(alpha: 0.16)
                          : AppColors.rewardAmberPastel)
                    : context.subtleBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                entry.status.isPending
                    ? 'Diajukan ${formatSubmissionDate(entry.submittedAt)} · '
                          'Masih bisa ditinjau & diedit sebelum diputuskan Admin.'
                    : 'Pembaruan terakhir: ${formatSubmissionDate(entry.submittedAt)}',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: entry.status.isPending
                      ? (context.isDarkMode
                            ? AppColors.rewardAmber
                            : AppColors.rewardAmberText)
                      : context.textSecondary,
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget? _buildBottomBar(ContributorDestinationEntry entry) {
    if (entry.status == DestinationEntryStatus.pendingRemoval) {
      if (entry.submissionId == null) return null;
      return ContributorBottomBar(
        child: SizedBox(
          height: 48,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _isBusy ? null : () => _withdraw(entry),
            style: OutlinedButton.styleFrom(
              foregroundColor: context.textPrimary,
              side: BorderSide(color: context.borderLight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Tarik Pengajuan Hapus',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      );
    }

    if (entry.isEditingPendingSubmission) {
      return ContributorBottomBar(
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton(
                  key: const ValueKey('detail-withdraw-button'),
                  onPressed: _isBusy ? null : () => _withdraw(entry),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.textPrimary,
                    side: BorderSide(color: context.borderLight),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Tarik Pengajuan',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ContributorPrimaryButton(
                key: const ValueKey('detail-edit-pending-button'),
                label: 'Edit Pengajuan',
                icon: Icons.edit_rounded,
                isBusy: _isBusy,
                onPressed: () => _openEdit(entry),
              ),
            ),
          ],
        ),
      );
    }

    return ContributorBottomBar(
      child: Row(
        children: [
          if (entry.status == DestinationEntryStatus.active) ...[
            SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: _isBusy ? null : () => _proposeRemoval(entry),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.errorRedText,
                  side: const BorderSide(color: Color(0xFFFCA5A5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Hapus',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: ContributorPrimaryButton(
              label: entry.status == DestinationEntryStatus.rejected
                  ? 'Perbaiki & Kirim Ulang'
                  : 'Ajukan Perubahan',
              icon: Icons.edit_rounded,
              isBusy: _isBusy,
              onPressed: () => _openEdit(entry),
            ),
          ),
        ],
      ),
    );
  }
}

class _FactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _FactTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: context.brandColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: context.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
