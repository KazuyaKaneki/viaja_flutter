import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeStreakWidget extends StatelessWidget {
  final int streakCount;

  const HomeStreakWidget({
    super.key,
    this.streakCount = 5,
  });

  @override
  Widget build(BuildContext context) {
    final days = [
      {'day': 'Sen', 'active': true, 'isFlame': false},
      {'day': 'Sel', 'active': true, 'isFlame': false},
      {'day': 'Rab', 'active': true, 'isFlame': false},
      {'day': 'Kam', 'active': true, 'isFlame': false},
      {'day': 'Jum', 'active': true, 'isFlame': true},
      {'day': 'Sab', 'active': false, 'isFlame': false},
      {'day': 'Min', 'active': false, 'isFlame': false},
    ];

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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFFF97316),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$streakCount Hari Streak',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        'Jaga streak-mu hari ini',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '+20 XP hari ini',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days.map((d) {
              final isFlame = d['isFlame'] as bool;
              final isActive = d['active'] as bool;
              final label = d['day'] as String;

              return Column(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isFlame
                          ? const Color(0xFFF97316)
                          : isActive
                              ? const Color(0xFFEFF6FF)
                              : const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                      border: isFlame
                          ? Border.all(color: const Color(0xFFEA580C), width: 1.5)
                          : isActive
                              ? Border.all(
                                  color: const Color(0xFFBFDBFE), width: 1.5)
                              : null,
                    ),
                    child: Center(
                      child: isFlame
                          ? const Icon(
                              Icons.local_fire_department_rounded,
                              size: 20,
                              color: Colors.white,
                            )
                          : isActive
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: Color(0xFF0286C9),
                                )
                              : Text(
                                  '·',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight:
                          isActive ? FontWeight.w600 : FontWeight.w400,
                      color: isActive
                          ? const Color(0xFF0F172A)
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
