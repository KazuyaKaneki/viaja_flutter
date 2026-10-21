import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/scan_qr_view.dart';

class HomeQuickMenuWidget extends ConsumerWidget {
  const HomeQuickMenuWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: _buildItem(
              context: context,
              icon: Icons.qr_code_scanner_rounded,
              label: 'Scan QR',
              iconColor: AppColors.buttonBlue,
              bgColor: AppColors.skyBlueBadge,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ScanQrView()),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildItem(
              context: context,
              icon: Icons.flag_rounded,
              label: 'Misi',
              iconColor: AppColors.missionPurple,
              bgColor: AppColors.missionPurplePastel,
              onTap: () =>
                  ref.read(homeViewModelProvider.notifier).setNavIndex(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildItem(
              context: context,
              icon: Icons.card_giftcard_rounded,
              label: 'Hadiah',
              iconColor: AppColors.rewardAmber,
              bgColor: AppColors.rewardAmberPastel,
              onTap: () =>
                  ref.read(homeViewModelProvider.notifier).setNavIndex(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color iconColor,
    required Color bgColor,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.slateBorder),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
