import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/home/presentation/views/scan_qr_view.dart';

class HomeQuickMenuWidget extends StatelessWidget {
  const HomeQuickMenuWidget({super.key});

  @override
  Widget build(BuildContext context) {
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
              bgColor: const Color(0xFFEFF6FF),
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
              iconColor: const Color(0xFF8B5CF6),
              bgColor: const Color(0xFFF5F3FF),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HubMisiView()),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildItem(
              context: context,
              icon: Icons.card_giftcard_rounded,
              label: 'Hadiah',
              iconColor: const Color(0xFFF59E0B),
              bgColor: const Color(0xFFFEF3C7),
              onTap: null,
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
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
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
