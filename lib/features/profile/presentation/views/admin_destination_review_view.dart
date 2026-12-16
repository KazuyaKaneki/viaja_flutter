import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/features/profile/domain/models/admin_curation_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/admin_curation_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';
import 'package:viaja_app/features/profile/presentation/widgets/submission_preview_helpers.dart';

/// Admin curation detail view for a contributor's destination submission
/// (`create`, `update`, or `delete`). Supports optional approval notes and
/// mandatory rejection notes.
class AdminDestinationReviewView extends ConsumerStatefulWidget {
  final AdminDestinationSubmission submission;

  /// Optional test overrides for unit/widget testing without network mocks.
  final Future<String?> Function(String? notes)? onApproveOverride;
  final Future<String?> Function(String notes)? onRejectOverride;

  const AdminDestinationReviewView({
    super.key,
    required this.submission,
    this.onApproveOverride,
    this.onRejectOverride,
  });

  @override
  ConsumerState<AdminDestinationReviewView> createState() =>
      _AdminDestinationReviewViewState();
}

class _AdminDestinationReviewViewState
    extends ConsumerState<AdminDestinationReviewView> {
  final _notesController = TextEditingController();
  bool _isBusy = false;
  String? _notesError;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String _categoryLabel() {
    final fields = widget.submission.mergedFields;
    final cat = fields['category'];
    if (cat is Map && cat['name'] != null) {
      final text = cat['name'].toString().trim();
      if (text.isNotEmpty) return text;
    }
    final trek = fields['trekking_category']?.toString().trim();
    if (trek != null && trek.isNotEmpty) return trek;
    return 'Destinasi Wisata';
  }

  Future<void> _handleApprove() async {
    setState(() {
      _notesError = null;
      _isBusy = true;
    });
    final notes = _notesController.text.trim();
    final error = widget.onApproveOverride != null
        ? await widget.onApproveOverride!(notes.isEmpty ? null : notes)
        : await ref
              .read(adminCurationViewModelProvider.notifier)
              .approveDestination(
                widget.submission.id,
                notes: notes.isEmpty ? null : notes,
              );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (error != null) {
      showContributorSnack(context, error);
      return;
    }
    showContributorSnack(context, 'Pengajuan disetujui & diterbitkan.');
    AppNav.maybePop(context, true);
  }

  Future<void> _handleReject() async {
    final notes = _notesController.text.trim();
    if (notes.isEmpty) {
      setState(() {
        _notesError = 'Catatan wajib diisi saat menolak pengajuan.';
      });
      return;
    }
    setState(() {
      _notesError = null;
      _isBusy = true;
    });
    final error = widget.onRejectOverride != null
        ? await widget.onRejectOverride!(notes)
        : await ref
              .read(adminCurationViewModelProvider.notifier)
              .rejectDestination(widget.submission.id, notes: notes);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (error != null) {
      showContributorSnack(context, error);
      return;
    }
    showContributorSnack(context, 'Pengajuan ditolak dan kontributor diberi tahu.');
    AppNav.maybePop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final sub = widget.submission;
    final info = sub.info;
    final gallery = sub.galleryUrls;
    final totalPhotos =
        (sub.coverImageUrl != null && sub.coverImageUrl!.isNotEmpty ? 1 : 0) +
        gallery.length;
    final categoryName = _categoryLabel();
    final coords = formatCoordinatesSummary(
      sub.checkInLatitude,
      sub.checkInLongitude,
    );

    return ContributorScaffold(
      title: 'Kurasi Destinasi',
      requireAdmin: true,
      bottomBar: AdminReviewBottomBar(
        isBusy: _isBusy,
        onReject: _handleReject,
        onApprove: _handleApprove,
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
              initials: sub.contributorInitials,
              contributorName: sub.contributorName,
              metaText:
                  '${sub.actionLabel} · ${formatRelativeTimeId(sub.createdAt)}',
              actionBadgeLabel: sub.shortActionTag,
            ),
            const SizedBox(height: 14),
            SubmissionHeroPhoto(
              imageUrl: sub.coverImageUrl,
              photoCount: totalPhotos,
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sub.name,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sub.region,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: context.textSecondary,
                        ),
                      ),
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
                    '+${sub.xpReward} XP',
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
            const SizedBox(height: 14),
            SubmissionSpecCard(
              title: 'DATA UNTUK DIVERIFIKASI',
              rows: [
                (label: 'Kategori', value: categoryName),
                (
                  label: 'Koordinat GPS',
                  value: '$coords (Radius ${sub.checkInRadiusMeters} m)',
                ),
                (label: 'Jam Buka', value: formatOpeningHoursSummary(info)),
                (label: 'Tiket Masuk', value: formatTicketPriceSummary(info)),
              ],
            ),
            if (sub.description != null && sub.description!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Deskripsi Destinasi',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                sub.description!,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: context.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
            if (info.safetyRules.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Aturan Keselamatan (${info.safetyRules.length})',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              for (final rule in info.safetyRules)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• $rule',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: context.textSecondary,
                    ),
                  ),
                ),
            ],
            if (gallery.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Galeri Foto (${gallery.length})',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: gallery.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, index) => ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 104,
                      child: Image(
                        image: destinationImageProvider(gallery[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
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
