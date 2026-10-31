import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_zoom.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExplorationEventPins {
  const ExplorationEventPins._();

  static LatLng pointOf(EventStopProximity stop) =>
      LatLng(stop.location.latitude, stop.location.longitude);

  static CircleLayer radiusLayer(List<EventStopProximity> stops) {
    return CircleLayer(
      circles: [
        for (final stop in stops)
          if (stop.location.hasCoordinates)
            CircleMarker(
              point: pointOf(stop),
              radius: stop.location.radiusMeters,
              useRadiusInMeter: true,
              color: AppColors.infoCyan.withValues(alpha: 0.12),
              borderColor: AppColors.infoCyanDark.withValues(alpha: 0.7),
              borderStrokeWidth: 1.5,
            ),
      ],
    );
  }

  static List<Marker> markers({
    required List<EventStopProximity> stops,
    required String? selectedId,
    required ValueChanged<EventStopProximity> onTap,
  }) {
    return [
      for (final stop in stops)
        if (stop.location.hasCoordinates)
          Marker(
            key: ValueKey('event-pin-${stop.location.id}'),
            point: pointOf(stop),
            width: 120,
            height: 78,
            alignment: Alignment.topCenter,
            child: ExplorationEventPinMarker(
              stop: stop,
              isSelected: stop.location.id == selectedId,
              onTap: () => onTap(stop),
            ),
          ),
    ];
  }
}

class ExplorationEventPinMarker extends StatelessWidget {
  final EventStopProximity stop;
  final bool isSelected;
  final VoidCallback onTap;

  const ExplorationEventPinMarker({
    super.key,
    required this.stop,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ring = stop.isClaimed
        ? AppColors.successGreen
        : stop.isInRange
        ? AppColors.infoCyan
        : AppColors.streakOrange;
    final showLabel = ExplorationPinZoom.showsLabel(context);
    return Semantics(
      button: true,
      label: 'Pos event ${stop.location.name}',
      child: Material(
               color: Colors.transparent,
               child: InkWell(
                 borderRadius: BorderRadius.circular(12),
                 onTap: onTap,
        child: ExplorationZoomScaledPin(
          anchor: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.12 : 1,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: AppColors.eventHeroNavyGradient,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ring, width: 2.5),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.eventShadowNavy,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    stop.isClaimed
                        ? Icons.check_rounded
                        : Icons.vpn_key_rounded,
                    size: 20,
                    color: stop.isClaimed ? AppColors.successGreen : ring,
                  ),
                ),
              ),
              if (showLabel) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.eventNavyStart,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Kode ${stop.location.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
               ),
             ),
    );
  }
}

class ExplorationEventPinCard extends StatelessWidget {
  final EventStopProximity stop;
  final String eventTitle;
  final VoidCallback onClose;
  final VoidCallback onScan;
  final VoidCallback onOpenEvent;

  const ExplorationEventPinCard({
    super.key,
    required this.stop,
    required this.eventTitle,
    required this.onClose,
    required this.onScan,
    required this.onOpenEvent,
  });

  @override
  Widget build(BuildContext context) {
    final location = stop.location;
    return Container(
      key: const ValueKey('exploration-event-pin-card'),
      decoration: BoxDecoration(
        gradient: AppColors.eventHeroNavyGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: AppColors.eventShadowNavy,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: Image.asset(
                    location.photoAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        const ColoredBox(color: AppColors.eventCardDark),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pos event · $eventTitle',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.infoCyan,
                      ),
                    ),
                    Text(
                      location.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ViajaChip(
                      label: stop.rangeLabel,
                      icon: stop.isClaimed
                          ? Icons.check_circle_rounded
                          : stop.isInRange
                          ? Icons.my_location_rounded
                          : Icons.near_me_rounded,
                      backgroundColor: AppColors.eventGlassFill,
                      textColor: stop.isClaimed
                          ? AppColors.successGreen
                          : stop.isInRange
                          ? AppColors.infoCyan
                          : AppColors.streakOrange,
                      fontSize: 10.5,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Tutup',
                onPressed: onClose,
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.eventMutedOnDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onOpenEvent,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.cardWhite,
                    side: const BorderSide(color: AppColors.eventGlassBorder),
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Buka Event'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  key: const ValueKey('exploration-event-pin-scan'),
                  onPressed: stop.canScan ? onScan : null,
                  icon: Icon(
                    stop.canScan
                        ? Icons.qr_code_scanner_rounded
                        : Icons.lock_rounded,
                    size: 16,
                  ),
                  label: Text(stop.isClaimed ? 'Ditemukan' : 'Pindai Kode'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cardWhite,
                    foregroundColor: AppColors.eventNavyStart,
                    disabledBackgroundColor: AppColors.eventGlassFill,
                    disabledForegroundColor: AppColors.eventMutedOnDark,
                    elevation: 0,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (!stop.isClaimed && !stop.isInRange) ...[
            const SizedBox(height: 8),
            Text(
              'Pindai aktif saat kamu berada dalam radius ${location.radiusMeters.round()} m.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.eventMutedOnDark,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
