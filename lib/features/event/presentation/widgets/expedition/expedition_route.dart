import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExpeditionRoute extends StatelessWidget {
  final List<EventStopProximity> stops;
  final bool isEventActive;
  final ValueChanged<EventStopProximity> onNavigate;
  final ValueChanged<EventStopProximity> onScan;
  final ValueChanged<EventStopProximity> onClue;

  const ExpeditionRoute({
    super.key,
    required this.stops,
    required this.isEventActive,
    required this.onNavigate,
    required this.onScan,
    required this.onClue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < stops.length; i++)
          _RouteStop(
            key: ValueKey('expedition-stop-${stops[i].location.id}'),
            stop: stops[i],
            isLast: i == stops.length - 1,
            isEventActive: isEventActive,
            onNavigate: () => onNavigate(stops[i]),
            onScan: () => onScan(stops[i]),
            onClue: () => onClue(stops[i]),
          ),
      ],
    );
  }
}

class _RouteStop extends StatelessWidget {
  final EventStopProximity stop;
  final bool isLast;
  final bool isEventActive;
  final VoidCallback onNavigate;
  final VoidCallback onScan;
  final VoidCallback onClue;

  const _RouteStop({
    super.key,
    required this.stop,
    required this.isLast,
    required this.isEventActive,
    required this.onNavigate,
    required this.onScan,
    required this.onClue,
  });

  Color _nodeColor(BuildContext context) {
    if (stop.isClaimed) return AppColors.successGreen;
    if (stop.isInRange) return AppColors.infoCyanDark;
    return context.isDarkMode ? context.brandColor : AppColors.eventNavyEnd;
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                const SizedBox(height: 14),
                _RouteNode(
                  label: '${stop.location.orderIndex}',
                  color: _nodeColor(context),
                  isClaimed: stop.isClaimed,
                  isPulsing: stop.canScan,
                ),
                if (!isLast)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: EventHeroDashedLine(
                        axis: Axis.vertical,
                        color: stop.isClaimed
                            ? AppColors.successGreen
                            : context.borderLight,
                        dash: 5,
                        gap: 4,
                        thickness: 2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: _StopCard(
                stop: stop,
                isEventActive: isEventActive,
                onNavigate: onNavigate,
                onScan: onScan,
                onClue: onClue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteNode extends StatelessWidget {
  final String label;
  final Color color;
  final bool isClaimed;
  final bool isPulsing;

  const _RouteNode({
    required this.label,
    required this.color,
    required this.isClaimed,
    required this.isPulsing,
  });

  @override
  Widget build(BuildContext context) {
    final node = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: context.cardBg, width: 3),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: isClaimed
          ? const Icon(
              Icons.check_rounded,
              size: 18,
              color: AppColors.cardWhite,
            )
          : Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.cardWhite,
              ),
            ),
    );
    if (!isPulsing) return node;
    return _PulseHalo(color: color, child: node);
  }
}

class _PulseHalo extends StatefulWidget {
  final Color color;
  final Widget child;

  const _PulseHalo({required this.color, required this.child});

  @override
  State<_PulseHalo> createState() => _PulseHaloState();
}

class _PulseHaloState extends State<_PulseHalo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    if (!WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = Curves.easeOut.transform(_controller.value);
              return Transform.scale(
                scale: 1 + t * 0.8,
                child: Opacity(opacity: (1 - t) * 0.45, child: child),
              );
            },
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  final EventStopProximity stop;
  final bool isEventActive;
  final VoidCallback onNavigate;
  final VoidCallback onScan;
  final VoidCallback onClue;

  const _StopCard({
    required this.stop,
    required this.isEventActive,
    required this.onNavigate,
    required this.onScan,
    required this.onClue,
  });

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// "21.05" for today, "23 Okt 21.05" for another day, so a claim time
  /// is never ambiguous across a multi-day event.
  String _formatTime(DateTime time) {
    String two(int v) => v.toString().padLeft(2, '0');
    final local = time.toLocal();
    final now = DateTime.now();
    final clock = '${two(local.hour)}.${two(local.minute)}';
    final isToday =
        local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    if (isToday) return clock;
    return '${local.day} ${_months[local.month - 1]} $clock';
  }

  @override
  Widget build(BuildContext context) {
    final location = stop.location;
    final claimedAt = location.claimedAt;
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: stop.canScan
              ? AppColors.infoCyan.withValues(alpha: 0.7)
              : context.borderColor,
          width: stop.canScan ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withValues(alpha: 0.24)
                : AppColors.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 112,
            child: Stack(
              fit: StackFit.expand,
              children: [
                EventHeroPhoto(asset: location.photoAsset),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.eventStubScrimGradient,
                  ),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: EventHeroGlassChip(
                    icon: Icons.flag_rounded,
                    label: 'Pos ${location.orderIndex}',
                    background: AppColors.eventPhotoChipFill,
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Semantics(
                    button: true,
                    label: 'Petunjuk ${location.name}',
                    child: Material(
                      color: AppColors.eventPhotoChipFill,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onClue,
                        child: const SizedBox(
                          width: 34,
                          height: 34,
                          child: Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 18,
                            color: AppColors.rewardAmber,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 10,
                  child: Text(
                    location.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  location.region,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: context.textMuted,
                  ),
                ),
                if (location.spotLabel.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.qr_code_2_rounded,
                        size: 14,
                        color: context.isDarkMode
                            ? context.brandColor
                            : AppColors.eventNavyEnd,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location.spotLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _statusChip(context, claimedAt),
                    ViajaChip(
                      label: 'Radius ${location.radiusMeters.round()} m',
                      icon: Icons.radar_rounded,
                      backgroundColor: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.16)
                          : AppColors.eventNavyTint,
                      textColor: context.isDarkMode
                          ? context.brandColor
                          : AppColors.eventNavyEnd,
                      fontSize: 10.5,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildActions(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(BuildContext context, DateTime? claimedAt) {
    final isDark = context.isDarkMode;
    if (stop.isClaimed) {
      return ViajaChip(
        key: ValueKey('stop-status-${stop.location.id}'),
        label: claimedAt == null
            ? 'Kode ditemukan'
            : 'Ditemukan ${_formatTime(claimedAt)}',
        icon: Icons.check_circle_rounded,
        backgroundColor: isDark
            ? AppColors.successGreen.withValues(alpha: 0.16)
            : AppColors.successGreenPastel,
        textColor: isDark
            ? const Color(0xFF4ADE80)
            : AppColors.successGreenText,
        fontSize: 10.5,
      );
    }
    if (stop.isInRange) {
      return ViajaChip(
        key: ValueKey('stop-status-${stop.location.id}'),
        label: 'Di lokasi · siap pindai',
        icon: Icons.my_location_rounded,
        backgroundColor: isDark
            ? AppColors.infoCyan.withValues(alpha: 0.16)
            : AppColors.infoCyanPastel,
        textColor: isDark ? AppColors.infoCyan : AppColors.infoCyanText,
        fontSize: 10.5,
      );
    }
    return ViajaChip(
      key: ValueKey('stop-status-${stop.location.id}'),
      label: '${stop.distanceLabel} dari kamu',
      icon: Icons.near_me_rounded,
      backgroundColor: isDark
          ? AppColors.streakOrange.withValues(alpha: 0.16)
          : AppColors.streakOrangePastel,
      textColor: isDark ? AppColors.streakOrange : AppColors.streakOrangeText,
      fontSize: 10.5,
    );
  }

  Widget _buildActions(BuildContext context) {
    if (stop.isClaimed) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onNavigate,
          icon: const Icon(Icons.map_outlined, size: 16),
          label: const Text('Lihat di Peta'),
          style: _outlinedStyle(context),
        ),
      );
    }
    final canScan = isEventActive && stop.canScan;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: ValueKey('stop-navigate-${stop.location.id}'),
            onPressed: onNavigate,
            icon: const Icon(Icons.near_me_rounded, size: 16),
            label: const Text('Navigasi'),
            style: _outlinedStyle(context),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            key: ValueKey('stop-scan-${stop.location.id}'),
            onPressed: canScan ? onScan : null,
            icon: Icon(
              canScan ? Icons.qr_code_scanner_rounded : Icons.lock_rounded,
              size: 16,
            ),
            label: Text(canScan ? 'Pindai Kode' : 'Pindai'),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.isDarkMode
                  ? context.brandColor
                  : AppColors.eventNavyEnd,
              foregroundColor: context.isDarkMode
                  ? const Color(0xFF082F49)
                  : AppColors.cardWhite,
              disabledBackgroundColor: context.dividerColor,
              disabledForegroundColor: context.textMuted,
              elevation: 0,
              minimumSize: const Size.fromHeight(44),
              textStyle: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  ButtonStyle _outlinedStyle(BuildContext context) {
    return OutlinedButton.styleFrom(
      foregroundColor: context.isDarkMode
          ? context.brandColor
          : AppColors.eventNavyEnd,
      side: BorderSide(color: context.borderLight),
      minimumSize: const Size.fromHeight(44),
      textStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
