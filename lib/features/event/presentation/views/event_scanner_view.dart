import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/features/event/presentation/views/event_leaderboard_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_clue_sheet.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_manual_code_dialog.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_scanner_overlay.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_validation_result_sheet.dart';

class EventScannerView extends ConsumerStatefulWidget {
  final String locationId;

  const EventScannerView({super.key, required this.locationId});

  @override
  ConsumerState<EventScannerView> createState() => _EventScannerViewState();
}

class _EventScannerViewState extends ConsumerState<EventScannerView> {
  bool _isFlashOn = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(eventViewModelProvider);
    final viewModel = ref.read(eventViewModelProvider.notifier);

    final location = state.locations.firstWhere(
      (loc) => loc.id == widget.locationId,
      orElse: () => state.selectedLocation,
    );

    final isClaimed = location.status == EventKeyStatus.claimed;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.eventBackgroundDark,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scannerSize = (constraints.maxWidth * 0.70).clamp(
                220.0,
                270.0,
              );

              return ResponsiveCenter(
                maxWidth: 640,
                child: Column(
                  children: [
                    _buildHeader(context),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: EventScannerOverlay(size: scannerSize),
                          ),
                        ),
                      ),
                    ),
                    _buildBottomPanel(
                      context,
                      ref,
                      location: location,
                      isClaimed: isClaimed,
                      viewModel: viewModel,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.cardWhite,
              size: 20,
            ),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.cardWhite.withValues(alpha: 0.1),
              shape: const CircleBorder(),
            ),
          ),
          if (!kIsWeb)
            IconButton(
              onPressed: () {
                setState(() {
                  _isFlashOn = !_isFlashOn;
                });
              },
              icon: Icon(
                Icons.flash_on_rounded,
                color: _isFlashOn ? AppColors.rewardAmber : AppColors.cardWhite,
                size: 20,
              ),
              style: IconButton.styleFrom(
                backgroundColor: _isFlashOn
                    ? AppColors.rewardAmberPastel
                    : AppColors.cardWhite.withValues(alpha: 0.1),
                shape: const CircleBorder(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomPanel(
    BuildContext context,
    WidgetRef ref, {
    required EventLocation location,
    required bool isClaimed,
    required EventViewModel viewModel,
  }) {
    final state = ref.watch(eventViewModelProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.eventCardDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isClaimed
                    ? AppColors.eventCardBorder
                    : AppColors.eventBorderCyan,
                width: 1.2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowMedium,
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.infoCyanDark.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.infoCyan.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.infoCyan,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        location.name,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isClaimed ? 'Kunci Diperoleh' : 'Kunci Tersedia',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isClaimed
                              ? AppColors.slateTextLight
                              : AppColors.rewardAmber,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => EventClueSheet.show(context, location),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.infoCyanDark.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.infoCyan.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      '3 Clue',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.infoCyan,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                InkWell(
                  onTap: () async {
                    final manualCode = await EventManualCodeDialog.show(
                      context,
                      locationName: location.name,
                    );
                    if (manualCode != null && manualCode.isNotEmpty) {
                      final result = await viewModel.claimKey(
                        location.id,
                        manualCode,
                      );
                      if (context.mounted) {
                        _showValidationResult(
                          context,
                          result,
                          ref.read(eventViewModelProvider).currentUserEntry,
                          location,
                        );
                      }
                    }
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.eventSurfaceDark,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.infoCyan.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.keyboard_outlined,
                          size: 12,
                          color: AppColors.infoCyan,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'Kode Manual',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.infoCyan,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.cyanVibrant, AppColors.brandBlue],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cyanVibrant.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: state.isValidating
                    ? null
                    : () {
                        final result = viewModel.simulateQrScan(location.id);
                        _showValidationResult(
                          context,
                          result,
                          ref.read(eventViewModelProvider).currentUserEntry,
                          location,
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.transparent,
                  shadowColor: AppColors.transparent,
                  foregroundColor: AppColors.cardWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: state.isValidating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.cardWhite,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.qr_code_scanner_rounded,
                            size: 20,
                            color: AppColors.cardWhite,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Validasi QR Code Sekarang',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.cardWhite,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showValidationResult(
    BuildContext context,
    dynamic result,
    dynamic currentUserEntry,
    EventLocation location,
  ) {
    EventValidationResultSheet.show(
      context,
      result: result,
      currentUserEntry: currentUserEntry,
      location: location,
      onOpenLeaderboard: () {
        AppNav.pushReplacement(
          context,
          AppRoutes.eventLeaderboard,
          fallback: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const EventLeaderboardView()),
          ),
        );
      },
      onContinue: () {
        Navigator.of(context).pop();
      },
    );
  }
}
