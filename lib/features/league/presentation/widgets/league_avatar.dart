import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/features/league/domain/models/league_participant.dart';

class LeagueAvatar extends StatelessWidget {
  final LeagueParticipant participant;
  final double size;
  final Color borderColor;
  final double borderWidth;
  final double badgeSize;
  final List<BoxShadow> shadows;

  const LeagueAvatar({
    super.key,
    required this.participant,
    required this.size,
    this.borderColor = AppColors.slateBorder,
    this.borderWidth = 1,
    this.badgeSize = 18,
    this.shadows = const [],
  });

  static const List<(Color, Color)> _initialPalettes = [
    (AppColors.brandBluePastel, AppColors.leagueRankText),
    (AppColors.missionPurplePastel, AppColors.missionPurpleText),
    (AppColors.successGreenPastel, AppColors.successGreenText),
    (AppColors.socialPinkPastel, AppColors.socialPinkText),
    (AppColors.rewardAmberPastel, AppColors.rewardAmberText),
    (AppColors.infoCyanPastel, AppColors.infoCyanText),
  ];

  (Color, Color) get _palette {
    final hash = participant.id.codeUnits.fold<int>(0, (sum, c) => sum + c);
    return _initialPalettes[hash % _initialPalettes.length];
  }

  Widget _initials(double innerSize) {
    final palette = _palette;
    return Container(
      key: ValueKey('league-initials-${participant.id}'),
      width: innerSize,
      height: innerSize,
      alignment: Alignment.center,
      color: palette.$1,
      child: Text(
        participant.initials,
        style: GoogleFonts.poppins(
          fontSize: innerSize * 0.36,
          fontWeight: FontWeight.w700,
          color: palette.$2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final innerSize = size - borderWidth * 2;
    final image = participant.hasAvatar
        ? AppImagePath.image(
            participant.avatarPath,
            width: innerSize,
            height: innerSize,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _initials(innerSize),
          )
        : _initials(innerSize);

    return SizedBox(
      width: size + badgeSize * 0.3,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.cardBg,
              border: Border.all(
                color: borderColor == AppColors.slateBorder
                    ? context.borderColor
                    : borderColor,
                width: borderWidth,
              ),
              boxShadow: shadows,
            ),
            child: ClipOval(child: image),
          ),
          Positioned(
            top: -2,
            right: 0,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.brandBlue,
                shape: BoxShape.circle,
                border: Border.all(color: context.cardBg, width: 1.5),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Text(
                    '${participant.level}',
                    style: GoogleFonts.poppins(
                      fontSize: badgeSize * 0.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardWhite,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
