import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/league/domain/models/league_standing.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_avatar.dart';

class LeagueLeaderboardCard extends StatelessWidget {
  final List<LeagueStanding> rows;
  final int promotionCutoff;
  final ValueChanged<LeagueStanding> onTap;

  const LeagueLeaderboardCard({
    super.key,
    required this.rows,
    required this.promotionCutoff,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      final standing = rows[i];
      final next = i + 1 < rows.length ? rows[i + 1] : null;
      final showDivider = standing.rank == promotionCutoff && next != null;
      final hideBorder =
          next == null ||
          showDivider ||
          standing.isCurrentUser ||
          next.isCurrentUser;
      children.add(
        _LeagueLeaderboardRow(
          standing: standing,
          showBottomBorder: !hideBorder,
          onTap: () => onTap(standing),
        ),
      );
      if (showDivider) {
        children.add(LeaguePromotionDivider(cutoff: promotionCutoff));
      }
    }

    return Container(
      key: const ValueKey('league-leaderboard-card'),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.borderColor),
        boxShadow: context.isDarkMode
            ? null
            : [
                BoxShadow(
                  color: AppColors.brandBlue.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(children: children),
    );
  }
}

class _LeagueLeaderboardRow extends StatelessWidget {
  final LeagueStanding standing;
  final bool showBottomBorder;
  final VoidCallback onTap;

  const _LeagueLeaderboardRow({
    required this.standing,
    required this.showBottomBorder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final participant = standing.participant;
    final isUser = standing.isCurrentUser;
    final name = isUser ? 'Kamu · ${participant.name}' : participant.name;
    final radius = BorderRadius.circular(isUser ? 14 : 10);

    final content = SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Text(
                '${standing.rank}',
                key: ValueKey('league-row-rank-${participant.id}'),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.isDarkMode
                      ? context.brandColor
                      : AppColors.leagueRankText,
                ),
              ),
            ),
            LeagueAvatar(
              participant: participant,
              size: 44,
              borderColor: isUser ? context.brandColor : context.borderColor,
              borderWidth: isUser ? 2 : 1,
              badgeSize: 17,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: isUser ? FontWeight.w700 : FontWeight.w600,
                      color: isUser
                          ? (context.isDarkMode
                                ? context.brandColor
                                : AppColors.leagueRankText)
                          : context.textPrimary,
                    ),
                  ),
                  if (isUser)
                    Text(
                      participant.levelLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: context.isDarkMode
                            ? context.brandColor
                            : AppColors.leagueAccentTextDeep,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${AppNumberFormatter.formatThousands(participant.weeklyXp)} XP',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isUser
                    ? (context.isDarkMode
                          ? context.brandColor
                          : AppColors.leagueRankText)
                    : context.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      key: ValueKey('league-row-${participant.id}'),
      margin: isUser ? const EdgeInsets.symmetric(vertical: 4) : null,
      decoration: isUser
          ? BoxDecoration(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.16)
                  : AppColors.brandBluePastel,
              borderRadius: radius,
              border: Border.all(color: context.brandColor, width: 2),
              boxShadow: context.isDarkMode
                  ? null
                  : [
                      BoxShadow(
                        color: AppColors.brandBlue.withValues(alpha: 0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            )
          : BoxDecoration(
              border: showBottomBorder
                  ? Border(
                      bottom: BorderSide(color: context.borderColor),
                    )
                  : null,
            ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(borderRadius: radius, onTap: onTap, child: content),
      ),
    );
  }
}

class LeaguePromotionDivider extends StatelessWidget {
  final int cutoff;

  const LeaguePromotionDivider({super.key, required this.cutoff});

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: SizedBox(
        height: 2,
        child: CustomPaint(painter: _DashedLinePainter()),
      ),
    );
    return Padding(
      key: const ValueKey('league-promotion-divider'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          line,
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? AppColors.successGreen.withValues(alpha: 0.16)
                  : AppColors.leaguePromotionPillBackground,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: context.isDarkMode
                    ? AppColors.successGreen.withValues(alpha: 0.4)
                    : AppColors.leaguePromotionPillBorder,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.keyboard_arrow_up_rounded,
                  size: 16,
                  color: context.isDarkMode
                      ? const Color(0xFF4ADE80)
                      : AppColors.leaguePromotionPillText,
                ),
                const SizedBox(width: 2),
                Text(
                  'Batas naik · Top $cutoff',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.isDarkMode
                        ? const Color(0xFF4ADE80)
                        : AppColors.leaguePromotionPillText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          line,
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 5.0;
    const gap = 4.0;
    final paint = Paint()
      ..color = AppColors.leaguePromotionLine
      ..strokeWidth = 1.5;
    final y = size.height / 2;
    var x = 0.0;
    while (x < size.width) {
      final end = (x + dash).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) => false;
}
