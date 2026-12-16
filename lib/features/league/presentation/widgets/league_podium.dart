import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/league/domain/models/league_standing.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_avatar.dart';

class _PodiumStyle {
  final double avatarSize;
  final Color avatarBorder;
  final double avatarBorderWidth;
  final List<BoxShadow> avatarShadows;
  final double nameSize;
  final FontWeight nameWeight;
  final Color pillBackground;
  final Color pillText;
  final Color? pillBorder;
  final double pillFontSize;
  final double pedestalHeight;
  final LinearGradient pedestalGradient;
  final Color pedestalTop;
  final double pedestalTopWidth;
  final double rankFontSize;

  const _PodiumStyle({
    required this.avatarSize,
    required this.avatarBorder,
    required this.avatarBorderWidth,
    this.avatarShadows = const [],
    required this.nameSize,
    required this.nameWeight,
    required this.pillBackground,
    required this.pillText,
    this.pillBorder,
    required this.pillFontSize,
    required this.pedestalHeight,
    required this.pedestalGradient,
    required this.pedestalTop,
    required this.pedestalTopWidth,
    required this.rankFontSize,
  });

  static _PodiumStyle forRank(int rank) {
    switch (rank) {
      case 1:
        return _PodiumStyle(
          avatarSize: 50,
          avatarBorder: AppColors.rewardAmber,
          avatarBorderWidth: 3,
          avatarShadows: [
            BoxShadow(
              color: AppColors.rewardAmber.withValues(alpha: 0.45),
              blurRadius: 12,
            ),
          ],
          nameSize: 13,
          nameWeight: FontWeight.w700,
          pillBackground: AppColors.rewardAmberPastel,
          pillText: AppColors.rewardAmberText,
          pillBorder: AppColors.rewardAmberBorder,
          pillFontSize: 11,
          pedestalHeight: 96,
          pedestalGradient: AppColors.leagueGoldPedestalGradient,
          pedestalTop: AppColors.rewardAmberBorder,
          pedestalTopWidth: 6,
          rankFontSize: 34,
        );
      case 2:
        return const _PodiumStyle(
          avatarSize: 44,
          avatarBorder: AppColors.leagueSilverBadgeDeep,
          avatarBorderWidth: 2.5,
          nameSize: 12,
          nameWeight: FontWeight.w600,
          pillBackground: AppColors.leagueSilverCoreMid,
          pillText: AppColors.leagueSilverPillText,
          pillFontSize: 10,
          pedestalHeight: 72,
          pedestalGradient: AppColors.leagueSilverPedestalGradient,
          pedestalTop: AppColors.leagueSilverCoreMid,
          pedestalTopWidth: 5,
          rankFontSize: 28,
        );
      default:
        return const _PodiumStyle(
          avatarSize: 44,
          avatarBorder: AppColors.tierBronzeBorder,
          avatarBorderWidth: 2.5,
          nameSize: 12,
          nameWeight: FontWeight.w600,
          pillBackground: AppColors.leagueBronzePillBackground,
          pillText: AppColors.leagueBronzePillText,
          pillFontSize: 10,
          pedestalHeight: 56,
          pedestalGradient: AppColors.leagueBronzePedestalGradient,
          pedestalTop: AppColors.tierBronze,
          pedestalTopWidth: 5,
          rankFontSize: 24,
        );
    }
  }
}

class LeaguePodium extends StatelessWidget {
  final List<LeagueStanding> podium;
  final ValueChanged<LeagueStanding> onTap;

  const LeaguePodium({super.key, required this.podium, required this.onTap});

  LeagueStanding? _byRank(int rank) {
    for (final standing in podium) {
      if (standing.rank == rank) return standing;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final order = [2, 1, 3];
    final children = <Widget>[];
    for (var i = 0; i < order.length; i++) {
      final standing = _byRank(order[i]);
      if (i > 0) children.add(const SizedBox(width: 8));
      children.add(
        Expanded(
          flex: order[i] == 1 ? 11 : 10,
          child: standing == null
              ? const SizedBox.shrink()
              : _LeaguePodiumItem(
                  standing: standing,
                  onTap: () => onTap(standing),
                ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: children,
      ),
    );
  }
}

class _LeaguePodiumItem extends StatelessWidget {
  final LeagueStanding standing;
  final VoidCallback onTap;

  const _LeaguePodiumItem({required this.standing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final style = _PodiumStyle.forRank(standing.rank);
    final participant = standing.participant;
    final isFirst = standing.rank == 1;
    final name = participant.isCurrentUser ? 'Kamu' : participant.name;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey(
          'league-podium-${standing.rank}-${participant.isCurrentUser ? 'me' : participant.id}',
        ),
        borderRadius: BorderRadius.circular(style.avatarSize / 2),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isFirst)
              const SizedBox(
                width: 26,
                height: 18,
                child: CustomPaint(painter: LeagueCrownPainter()),
              ),
            if (isFirst) const SizedBox(height: 2),
            LeagueAvatar(
              participant: participant,
              size: style.avatarSize,
              borderColor: style.avatarBorder,
              borderWidth: style.avatarBorderWidth,
              badgeSize: isFirst ? 18 : 17,
              shadows: style.avatarShadows,
            ),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: style.nameSize,
                fontWeight: style.nameWeight,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? context.elevatedBg
                    : style.pillBackground,
                borderRadius: BorderRadius.circular(999),
                border: context.isDarkMode
                    ? Border.all(
                        color: style.pillBorder ?? style.avatarBorder,
                      )
                    : (style.pillBorder == null
                          ? null
                          : Border.all(color: style.pillBorder!)),
              ),
              child: Text(
                '${AppNumberFormatter.formatThousands(participant.weeklyXp)} XP',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: style.pillFontSize,
                  fontWeight: FontWeight.w700,
                  color: context.isDarkMode
                      ? context.textPrimary
                      : style.pillText,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: style.pedestalHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: style.pedestalGradient,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(isFirst ? 12 : 10),
                  bottom: const Radius.circular(4),
                ),
                border: Border(
                  top: BorderSide(
                    color: style.pedestalTop,
                    width: style.pedestalTopWidth,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: AppColors.cardWhite.withValues(alpha: 0.25),
                    blurRadius: 0,
                    spreadRadius: -2,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '${standing.rank}',
                style: GoogleFonts.poppins(
                  fontSize: style.rankFontSize,
                  fontWeight: FontWeight.w800,
                  color: AppColors.cardWhite,
                  height: 1,
                  shadows: [
                    Shadow(
                      color: AppColors.black.withValues(alpha: 0.25),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LeagueCrownPainter extends CustomPainter {
  const LeagueCrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.08, h * 0.88)
      ..lineTo(w * 0.04, h * 0.28)
      ..lineTo(w * 0.3, h * 0.55)
      ..lineTo(w * 0.5, h * 0.08)
      ..lineTo(w * 0.7, h * 0.55)
      ..lineTo(w * 0.96, h * 0.28)
      ..lineTo(w * 0.92, h * 0.88)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.rewardAmber);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.rewardAmberDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeJoin = StrokeJoin.round,
    );
    final dotPaint = Paint()..color = AppColors.tierGold;
    canvas.drawCircle(Offset(w * 0.5, h * 0.66), h * 0.09, dotPaint);
    canvas.drawCircle(Offset(w * 0.27, h * 0.72), h * 0.07, dotPaint);
    canvas.drawCircle(Offset(w * 0.73, h * 0.72), h * 0.07, dotPaint);
  }

  @override
  bool shouldRepaint(covariant LeagueCrownPainter oldDelegate) => false;
}
