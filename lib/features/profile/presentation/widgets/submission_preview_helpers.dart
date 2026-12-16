import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/destination_info.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';

/// Shared pure formatters and clean UI helpers for Contributor & Admin
/// destination / contribution preview screens so zero logic is duplicated.
String formatOpeningHoursSummary(DestinationInfo info) {
  final schedule = info.schedule;
  if (schedule == null) {
    return info.hoursNote ?? 'Belum diatur';
  }
  final mon = schedule.rangesOn(1);
  if (schedule.isSameEveryDay) {
    if (mon == null || mon.isEmpty) return info.hoursNote ?? 'Tutup sementara';
    if (mon.first.isAllDay) return 'Setiap hari 24 jam';
    final tz = timezoneAbbreviation(info.timezone);
    return 'Setiap hari ${mon.first.label} $tz';
  }
  if (mon != null && mon.isNotEmpty) {
    final tz = timezoneAbbreviation(info.timezone);
    return 'Senin ${mon.first.label} $tz (jadwal harian)';
  }
  return info.hoursNote ?? 'Jadwal harian bervariasi';
}

String formatTicketPriceSummary(DestinationInfo info) {
  final prices = info.prices;
  if (prices == null || prices.isEmpty) return 'Belum diisi';
  final entry = prices.where((p) => p.type == 'entry').toList();
  final target = entry.isNotEmpty ? entry : prices;
  final minAmount = target
      .map((p) => p.amount)
      .reduce((a, b) => a < b ? a : b);
  if (minAmount == 0) return 'Gratis';
  return target.length > 1
      ? 'Mulai ${formatRupiah(minAmount)}'
      : formatRupiah(minAmount);
}

List<String> extractGalleryUrls(Map<String, dynamic> fields) {
  final spots = fields['visual_spots'];
  if (spots is! List) return const [];
  final urls = <String>[];
  for (final spot in spots) {
    if (spot is! Map) continue;
    final url = spot['image_url']?.toString().trim() ?? '';
    if (url.isNotEmpty) urls.add(url);
  }
  return urls;
}

String formatSubmissionDate(DateTime? dt) {
  if (dt == null) return 'Baru saja';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  final local = dt.toLocal();
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return '${local.day} ${months[local.month - 1]} ${local.year} · $hh:$mm';
}

String formatRelativeTimeId(DateTime? dt) {
  if (dt == null) return 'Baru saja';
  final diff = DateTime.now().difference(dt.toLocal());
  if (diff.inMinutes < 1) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  if (diff.inDays < 7) return '${diff.inDays} hari lalu';
  return formatSubmissionDate(dt);
}

String formatCoordinatesSummary(double? lat, double? lng) {
  if (lat == null || lng == null) return 'Koordinat belum diisi';
  return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
}

/// Clean hero banner image with top-left badge and bottom-right photo count pill.
class SubmissionHeroPhoto extends StatelessWidget {
  final String? imageUrl;
  final int photoCount;
  final Widget? topBadge;

  const SubmissionHeroPhoto({
    super.key,
    required this.imageUrl,
    this.photoCount = 0,
    this.topBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 188,
          width: double.infinity,
          decoration: BoxDecoration(
            color: context.dividerColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: imageUrl == null || imageUrl!.isEmpty
              ? Center(
                  child: Icon(
                    Icons.landscape_outlined,
                    size: 44,
                    color: context.textMuted,
                  ),
                )
              : Image(
                  image: destinationImageProvider(imageUrl!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 40,
                      color: context.textMuted,
                    ),
                  ),
                ),
        ),
        if (topBadge != null) Positioned(top: 12, left: 12, child: topBadge!),
        if (photoCount > 0)
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xBF0F172A),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.photo_library_outlined,
                    size: 13,
                    color: AppColors.cardWhite,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '$photoCount foto',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Clean bordered specification card listing key verification rows without nested boxes.
class SubmissionSpecCard extends StatelessWidget {
  final String title;
  final List<({String label, String value})> rows;

  const SubmissionSpecCard({
    super.key,
    required this.title,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: context.brandColor,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Divider(height: 1, color: context.dividerColor),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    rows[i].label,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: context.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 6,
                  child: Text(
                    rows[i].value,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Shared Admin contributor strip showing initials avatar, name, relative time,
/// and submission action badge.
class AdminContributorStrip extends StatelessWidget {
  final String initials;
  final String contributorName;
  final String metaText;
  final String actionBadgeLabel;

  const AdminContributorStrip({
    super.key,
    required this.initials,
    required this.contributorName,
    required this.metaText,
    required this.actionBadgeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? context.brandColor.withValues(alpha: 0.14)
            : AppColors.brandBluePastel,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ResponsiveCenter(
        maxWidth: 960,
        child: Row(
          children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.brandBlue,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contributorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.isDarkMode
                        ? context.brandColor
                        : AppColors.brandBlueDark,
                  ),
                ),
                Text(
                  metaText,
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.elevatedBg
                  : AppColors.slateTextDark,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              actionBadgeLabel,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

/// Shared Admin curation notes card ("Catatan Kurasi" + "Wajib saat Tolak").
class AdminReviewNotesCard extends StatelessWidget {
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const AdminReviewNotesCard({
    super.key,
    required this.controller,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: errorText != null ? AppColors.badgeRed : context.borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Catatan Kurasi',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? AppColors.badgeRed.withValues(alpha: 0.16)
                      : AppColors.errorRedPastel,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Wajib saat Tolak',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: context.isDarkMode
                        ? AppColors.badgeRed
                        : AppColors.errorRedText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('admin-review-notes-field'),
            controller: controller,
            minLines: 3,
            maxLines: 5,
            onChanged: onChanged,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: context.textPrimary,
            ),
            decoration: InputDecoration(
              hintText:
                  'Tulis alasan penolakan atau catatan persetujuan untuk kontributor...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textMuted,
              ),
              isDense: true,
              contentPadding: const EdgeInsets.all(12),
              filled: true,
              fillColor: context.subtleBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: context.borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: context.borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: context.brandColor),
              ),
            ),
          ),
          if (errorText != null) ...[
            const SizedBox(height: 6),
            Text(
              errorText!,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.errorRedText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Sticky Admin decision bar with matching 12px corner radius across both buttons.
class AdminReviewBottomBar extends StatelessWidget {
  final bool isBusy;
  final VoidCallback onReject;
  final VoidCallback onApprove;
  final String approveLabel;

  const AdminReviewBottomBar({
    super.key,
    required this.isBusy,
    required this.onReject,
    required this.onApprove,
    this.approveLabel = 'Setujui & Terbit',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: context.cardBg,
        border: Border(top: BorderSide(color: context.borderColor)),
      ),
      child: ResponsiveCenter(
        maxWidth: 960,
        child: Row(
          children: [
          Expanded(
            flex: 4,
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                key: const ValueKey('admin-reject-button'),
                onPressed: isBusy ? null : onReject,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.errorRedText,
                  side: const BorderSide(color: Color(0xFFFCA5A5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Tolak',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 6,
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                key: const ValueKey('admin-approve-button'),
                onPressed: isBusy ? null : onApprove,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.successGreen,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.cardWhite,
                        ),
                      )
                    : Text(
                        approveLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

