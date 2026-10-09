import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeDailyQuestsWidget extends StatelessWidget {
  const HomeDailyQuestsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Misi Harian',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '2/3 Selesai',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0286C9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildQuestRow(
            title: 'Check-in di 1 destinasi',
            xp: '+50 XP',
            isCompleted: true,
          ),
          const Divider(height: 16, color: Color(0xFFF1F5F9)),
          _buildQuestRow(
            title: 'Unggah 1 foto jurnal',
            xp: '+25 XP',
            isCompleted: true,
          ),
          const Divider(height: 16, color: Color(0xFFF1F5F9)),
          _buildQuestRow(
            title: 'Beri stempel di 3 postingan',
            xp: '+15 XP',
            progressText: '2/3',
            isCompleted: false,
          ),
        ],
      ),
    );
  }

  Widget _buildQuestRow({
    required String title,
    required String xp,
    bool isCompleted = false,
    String? progressText,
  }) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: isCompleted
                ? const Color(0xFF10B981)
                : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(6),
            border: isCompleted
                ? null
                : Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: isCompleted
              ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isCompleted
                  ? const Color(0xFF64748B)
                  : const Color(0xFF0F172A),
              decoration: isCompleted ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
        if (progressText != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              progressText,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            xp,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFD97706),
            ),
          ),
        ),
      ],
    );
  }
}
