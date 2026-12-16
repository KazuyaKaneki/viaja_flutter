import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';

class BadgeTrailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final String statusTag;
  final List<ProfileBadge> badges;
  final ValueChanged<ProfileBadge> onBadgeTap;
  final String? linkLabel;
  final VoidCallback? onLink;

  const BadgeTrailSection({
    super.key,
    required this.title,
    required this.icon,
    required this.statusTag,
    required this.badges,
    required this.onBadgeTap,
    this.linkLabel,
    this.onLink,
  });

  @override
  Widget build(BuildContext context) {
    if (badges.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandBlue,
                  border: Border.all(
                    color: context.isDarkMode
                        ? context.brandColor.withValues(alpha: 0.35)
                        : AppColors.brandBluePastel,
                    width: 3,
                  ),
                ),
                child: Icon(icon, size: 13, color: AppColors.cardWhite),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              if (linkLabel != null)
                TextButton(
                  onPressed: onLink,
                  style: TextButton.styleFrom(
                    foregroundColor: context.brandColor,
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: Text(
                    linkLabel!,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Text(
                  statusTag,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: context.isDarkMode
                        ? context.brandColor
                        : AppColors.brandBlueDark,
                  ),
                ),
            ],
          ),
          Stack(
            children: [
              const Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 26,
                child: CustomPaint(painter: _TrailPainter()),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 36, top: 10),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const spacing = 8.0;
                    final width = (constraints.maxWidth - spacing * 2) / 3;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: 14,
                      children: [
                        for (final badge in badges)
                          SizedBox(
                            width: width,
                            child: BadgePatch(
                              badge: badge,
                              onTap: () => onBadgeTap(badge),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.brandBlue.withValues(alpha: 0.35)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final x = size.width / 2;
    var y = 4.0;
    while (y < size.height) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, math.min(y + 6, size.height)),
        paint,
      );
      y += 12;
    }
  }

  @override
  bool shouldRepaint(covariant _TrailPainter oldDelegate) => false;
}

class BadgePatch extends StatelessWidget {
  final ProfileBadge badge;
  final VoidCallback onTap;

  const BadgePatch({super.key, required this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final unlocked = badge.isUnlocked;
    final stitch = unlocked
        ? BadgeVisualHelper.getBadgeShadowColor(
            badge.iconKey,
            category: badge.category,
          ).withValues(alpha: 1)
        : context.borderColor;
    return Semantics(
      button: true,
      label: '${badge.name} ${unlocked ? 'terbuka' : 'terkunci'}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('badge-patch-${badge.id}'),
          borderRadius: BorderRadius.circular(38),
          onTap: onTap,
          child: Column(
          children: [
            SizedBox(
              width: 76,
              height: 76,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(76, 76),
                    painter: _PatchPainter(
                      stitch: stitch,
                      fillColor: context.cardBg,
                      progress: badge.hasProgress ? badge.progressRatio : null,
                    ),
                  ),
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: BadgeVisualHelper.getBadgeGradient(
                        badge.iconKey,
                        category: badge.category,
                        isUnlocked: unlocked,
                      ),
                    ),
                    child: Icon(
                      unlocked
                          ? BadgeVisualHelper.getBadgeIcon(badge.iconKey)
                          : Icons.lock_rounded,
                      size: 24,
                      color: AppColors.cardWhite,
                    ),
                  ),
                  if (badge.isNew)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Transform.rotate(
                        angle: 0.25,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.streakOrange,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Baru',
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cardWhite,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            ClipPath(
              clipper: const _RibbonClipper(),
              child: Container(
                width: double.infinity,
                // Room for two lines, so every ribbon in a row is as tall.
                constraints: const BoxConstraints(minHeight: 36),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                color: unlocked ? AppColors.brandBlue : context.dividerColor,
                child: Text(
                  badge.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    height: 1.25,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: unlocked
                        ? AppColors.cardWhite
                        : context.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              badge.hasProgress
                  ? '${badge.progressLabel} ${badge.progressUnit}'
                  : badge.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: context.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
  }
}

class _PatchPainter extends CustomPainter {
  final Color stitch;
  final Color fillColor;
  final double? progress;

  const _PatchPainter({
    required this.stitch,
    required this.fillColor,
    this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 3;
    canvas.drawCircle(center, radius, Paint()..color = fillColor);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = stitch.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    final dash = Paint()
      ..color = stitch
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    const segments = 28;
    final stitchRadius = radius - 6;
    for (var i = 0; i < segments; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: stitchRadius),
        (i / segments) * 2 * math.pi,
        math.pi / segments,
        false,
        dash,
      );
    }
    final value = progress;
    if (value != null) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * value,
        false,
        Paint()
          ..color = AppColors.rewardAmberDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PatchPainter oldDelegate) =>
      oldDelegate.stitch != stitch ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.progress != progress;
}

class _RibbonClipper extends CustomClipper<Path> {
  const _RibbonClipper();

  @override
  Path getClip(Size size) {
    const notch = 6.0;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - notch, size.height / 2)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(notch, size.height / 2)
      ..close();
  }

  @override
  bool shouldReclip(covariant _RibbonClipper oldClipper) => false;
}
