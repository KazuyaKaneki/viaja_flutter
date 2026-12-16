import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';

class ProfileTravelOdometer extends StatelessWidget {
  final double distanceKm;
  final int destinationsCount;
  final int followersCount;
  final int photosCount;
  final VoidCallback? onDistanceTap;
  final VoidCallback? onDestinationsTap;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onPhotosTap;

  const ProfileTravelOdometer({
    super.key,
    required this.distanceKm,
    required this.destinationsCount,
    required this.followersCount,
    required this.photosCount,
    this.onDistanceTap,
    this.onDestinationsTap,
    this.onFollowersTap,
    this.onPhotosTap,
  });

  factory ProfileTravelOdometer.fromProfile(
    UserProfile profile, {
    Key? key,
    VoidCallback? onDistanceTap,
    VoidCallback? onDestinationsTap,
    VoidCallback? onFollowersTap,
    VoidCallback? onPhotosTap,
  }) {
    return ProfileTravelOdometer(
      key: key,
      distanceKm: profile.distanceKm,
      destinationsCount: profile.destinationsCount,
      followersCount: profile.followersCount,
      photosCount: profile.photosCount,
      onDistanceTap: onDistanceTap,
      onDestinationsTap: onDestinationsTap,
      onFollowersTap: onFollowersTap,
      onPhotosTap: onPhotosTap,
    );
  }

  static const double _jakartaSurabayaKm = 780;

  @override
  Widget build(BuildContext context) {
    final digits = distanceKm.toStringAsFixed(1).replaceAll('.', ',');
    final trips = distanceKm / _jakartaSurabayaKm;
    return Column(
      key: const ValueKey('profile-travel-odometer'),
      children: [
        Material(
          color: AppColors.transparent,
          child: InkWell(
            key: const ValueKey('profile-odometer-distance'),
            onTap: onDistanceTap,
            borderRadius: BorderRadius.circular(22),
            child: Ink(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(
                gradient: AppColors.homeSecondaryHeroGradient,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.speed_rounded,
                        size: 16,
                        color: AppColors.cardWhite,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'ODOMETER PERJALANAN',
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                      if (onDistanceTap != null)
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: AppColors.cardWhite,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final char in digits.split(''))
                          _OdometerDigit(char: char),
                        const SizedBox(width: 6),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            'km',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cardWhite,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Di bawah ini hasilnya hanya "≈ 0,0×".
                  if (trips >= 0.05) ...[
                    const SizedBox(height: 10),
                    Text(
                      '≈ ${trips.toStringAsFixed(1).replaceAll('.', ',')}× perjalanan Jakarta–Surabaya',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AppColors.cardWhite.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _LuggageTag(
                key: const ValueKey('profile-tag-destinations'),
                icon: Icons.location_on_rounded,
                value: '$destinationsCount',
                label: 'Destinasi',
                color: AppColors.brandBlue,
                tilt: -0.03,
                onTap: onDestinationsTap,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _LuggageTag(
                key: const ValueKey('profile-tag-followers'),
                icon: Icons.groups_rounded,
                value: AppNumberFormatter.formatCompact(followersCount),
                label: 'Pengikut',
                color: AppColors.missionPurple,
                tilt: 0.02,
                onTap: onFollowersTap,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _LuggageTag(
                key: const ValueKey('profile-tag-photos'),
                icon: Icons.photo_camera_rounded,
                value: '$photosCount',
                label: 'Foto',
                color: AppColors.socialPink,
                tilt: -0.02,
                onTap: onPhotosTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OdometerDigit extends StatelessWidget {
  final String char;

  const _OdometerDigit({required this.char});

  @override
  Widget build(BuildContext context) {
    final isSeparator = char == ',';
    if (isSeparator) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Text(
          ',',
          style: GoogleFonts.robotoMono(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.cardWhite,
          ),
        ),
      );
    }
    return Container(
      width: 34,
      height: 46,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandBlueDark.withValues(alpha: 0.4),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            char,
            style: GoogleFonts.robotoMono(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.brandBlueDark,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            child: Container(
              height: 1,
              color: AppColors.slateBorder.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _LuggageTag extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final double tilt;
  final VoidCallback? onTap;

  const _LuggageTag({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.tilt,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tilt,
      child: Material(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: color, width: 1.5),
                      ),
                    ),
                    const Spacer(),
                    Icon(icon, size: 15, color: color),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
