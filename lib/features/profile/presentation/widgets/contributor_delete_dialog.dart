import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

class ContributorDeleteDialog extends StatelessWidget {
  final ContributorDestination destination;
  final VoidCallback onConfirm;

  const ContributorDeleteDialog({
    super.key,
    required this.destination,
    required this.onConfirm,
  });

  static Future<bool?> show(
    BuildContext context, {
    required ContributorDestination destination,
    required VoidCallback onConfirm,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => ContributorDeleteDialog(
        destination: destination,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.errorRedPastel,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                size: 32,
                color: AppColors.badgeRed,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Hapus Destinasi Permanen?',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.slateTextDark,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.slateBorder),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      destination.imagePath,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        width: 60,
                        height: 60,
                        color: AppColors.pageBackground,
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          color: AppColors.slateTextLight,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          destination.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.directions_walk_rounded,
                              size: 13,
                              color: AppColors.brandBlue,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${destination.distanceKm} km',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.slateTextMedium,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.terrain_rounded,
                              size: 13,
                              color: AppColors.rewardAmberDark,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${destination.elevationMdpl} mdpl',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.slateTextMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.successGreenPastel,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 10,
                                color: AppColors.successGreenText,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Aktif • Terverifikasi',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.successGreenText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.errorRedPastel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.badgeRed.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 20,
                    color: AppColors.badgeRed,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tindakan ini tidak dapat dibatalkan. Seluruh data rute, trek GPX, foto, ulasan, serta -150 XP Poin Reputasi Kurator akan dihapus permanen dari profil Anda.',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.slateTextDark,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                  onConfirm();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.badgeRed,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Ya, Hapus Permanen',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Batalkan Hapus',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slateTextMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
