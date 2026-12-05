import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/config/demo_config.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/utils/app_share_links.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/event/presentation/utils/event_navigation.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_prize_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_scan_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_clue_sheet.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_join_dialog.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_ketentuan_dialog.dart';
import 'package:viaja_app/features/event/presentation/widgets/expedition/expedition_header.dart';
import 'package:viaja_app/features/event/presentation/widgets/expedition/expedition_info_cards.dart';
import 'package:viaja_app/features/event/presentation/widgets/expedition/expedition_route.dart';

class EventExpeditionView extends ConsumerWidget {
  const EventExpeditionView({super.key});

  static const double _heroOverlap = 44;

  Future<void> _openScan(BuildContext context, String? locationId) async {
    if (!await ensureEventJoined(context)) return;
    if (!context.mounted) return;
    final target = locationId == null
        ? AppRoutes.eventScan
        : Uri(
            path: AppRoutes.eventScan,
            queryParameters: {'locationId': locationId},
          ).toString();
    AppNav.push(
      context,
      target,
      fallback: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EventScanView(locationId: locationId),
        ),
      ),
    );
  }

  void _openLeaderboard(BuildContext context) {
    AppNav.push(
      context,
      AppRoutes.eventLeaderboard,
      fallback: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => eventLeaderboardPage(context)),
      ),
    );
  }

  Future<void> _share(BuildContext context, EventState state) async {
    final babak = state.activeBabak;
    final places = state.locations.map((l) => l.name).join(', ');
    await Clipboard.setData(
      ClipboardData(
        text:
            'Ikut berburu kode rahasia "${babak.title}" di Viaja! '
            'Lokasi: $places · ${babak.periodText}. '
            'Hadiah utama: ${babak.grandPrize.title}. '
            '${AppShareLinks.event(babak.roundTitle)}',
      ),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Info event disalin ke clipboard'),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(eventViewModelProvider);
    final viewModel = ref.read(eventViewModelProvider.notifier);
    final stops = ref.watch(eventStopsProximityProvider);
    final scannable = ref.watch(eventScannableStopProvider);
    final nextPending = ref.watch(eventNextPendingStopProvider);
    final simulatedStop = ref.watch(eventSimulatedPositionProvider);
    final isActive = state.activeBabak.status == EventStatus.active;
    final heroHeight = 318 + MediaQuery.paddingOf(context).top;

    final String ctaLabel;
    final IconData ctaIcon;
    final VoidCallback? ctaAction;
    String? ctaCaption;
    final join = state.joinStatus;
    if (join == EventJoinStatus.notStarted) {
      ctaLabel = 'Segera dimulai';
      ctaIcon = Icons.schedule_rounded;
      ctaAction = null;
      ctaCaption = 'Tombol ikut aktif saat event dimulai';
    } else if (join == EventJoinStatus.canJoin) {
      ctaLabel = 'Ikuti Event';
      ctaIcon = Icons.flag_rounded;
      ctaAction = () => EventJoinDialog.show(context);
      ctaCaption = 'Ikuti dulu untuk bisa mengklaim kode';
    } else if (!isActive) {
      ctaLabel = 'Lihat Hasil Klasemen';
      ctaIcon = Icons.emoji_events_rounded;
      ctaAction = () => _openLeaderboard(context);
    } else if (state.hasFoundAllCodes || nextPending == null) {
      ctaLabel = 'Lihat Klasemen';
      ctaIcon = Icons.leaderboard_rounded;
      ctaAction = () => _openLeaderboard(context);
      ctaCaption = 'Semua kode ditemukan · tunggu hasil akhir event';
    } else if (scannable != null) {
      ctaLabel = 'Pindai Kode di ${scannable.location.name}';
      ctaIcon = Icons.qr_code_scanner_rounded;
      ctaAction = () => _openScan(context, scannable.location.id);
      ctaCaption = 'Kamu berada di lokasi event';
    } else {
      ctaLabel = 'Navigasi ke ${nextPending.location.name}';
      ctaIcon = Icons.near_me_rounded;
      ctaAction = () =>
          navigateToEventLocation(context, ref, nextPending.location.id);
      ctaCaption =
          '${nextPending.distanceLabel} dari lokasimu · '
          'pin event tersedia di peta Eksplorasi';
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        bottomNavigationBar: ExpeditionBottomBar(
          label: ctaLabel,
          icon: ctaIcon,
          onPressed: ctaAction,
          caption: ctaCaption,
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            await viewModel.refreshFromServer();
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  ExpeditionHero(
                    state: state,
                    onBack: () => Navigator.of(context).maybePop(),
                    onInfo: () => EventKetentuanDialog.show(
                      context,
                      terms: state.activeBabak.terms,
                      eventTitle: state.activeBabak.title,
                    ),
                    onShare: () => _share(context, state),
                  ),
                  ResponsiveCenter(
                    maxWidth: 1080,
                    padding: EdgeInsets.fromLTRB(
                      ResponsiveLayout.horizontalPadding(context),
                      heroHeight - _heroOverlap,
                      ResponsiveLayout.horizontalPadding(context),
                      0,
                    ),
                    child: ExpeditionTicketCard(
                      state: state,
                      onPrizeTap: () => AppNav.push(
                        context,
                        AppRoutes.eventPrize,
                        fallback: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const EventPrizeView(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: ResponsiveCenter(
                maxWidth: 1080,
                padding: EdgeInsets.fromLTRB(
                  ResponsiveLayout.horizontalPadding(context),
                  16,
                  ResponsiveLayout.horizontalPadding(context),
                  28,
                ),
                child: _buildExpeditionBody(
                  context,
                  ref,
                  state: state,
                  viewModel: viewModel,
                  stops: stops,
                  simulatedStop: simulatedStop,
                  isActive: isActive,
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildExpeditionBody(
    BuildContext context,
    WidgetRef ref, {
    required EventState state,
    required EventViewModel viewModel,
    required List<EventStopProximity> stops,
    required String? simulatedStop,
    required bool isActive,
  }) {
    final screenType = ResponsiveLayout.of(context);
    final progressStrip = ExpeditionProgressStrip(state: state);
    final routeHeader = ExpeditionSectionTitle(
      title: state.totalDestinations == 1
          ? 'Lokasi Kode Rahasia'
          : 'Rute Kode Rahasia',
      subtitle:
          'Kode hanya sah saat kamu berada di radius lokasi. '
          'Tekan Navigasi untuk membuka pin event di peta.',
    );
    final route = ExpeditionRoute(
      stops: stops,
      isEventActive: isActive,
      onNavigate: (stop) =>
          navigateToEventLocation(context, ref, stop.location.id),
      onScan: (stop) => _openScan(context, stop.location.id),
      onClue: (stop) => EventClueSheet.show(context, stop.location),
    );
    final howToWin = ExpeditionHowToWinCard(
      totalDestinations: state.totalDestinations,
      onReadTerms: () => EventKetentuanDialog.show(
        context,
        terms: state.activeBabak.terms,
        eventTitle: state.activeBabak.title,
      ),
    );
    final prizeCard = ExpeditionPrizeCard(state: state);
    final leaderboardHeader = ExpeditionSectionTitle(
      title: 'Klasemen Waktu Tercepat',
      actionLabel: 'Lihat semua',
      onAction: () => _openLeaderboard(context),
    );
    final leaderboardPreview = ExpeditionLeaderboardPreview(
      state: state,
      onOpen: () => _openLeaderboard(context),
    );
    final demoPanel = DemoConfig.isDemoMenuVisible
        ? ExpeditionDemoPanel(
            destinationCount: state.totalDestinations,
            stops: stops,
            simulatedStopId: simulatedStop,
            onDestinationCount: (count) {
              viewModel.setDestinationCount(count);
              final standing = ref.read(eventSimulatedPositionProvider);
              final stillExists = ref
                  .read(eventViewModelProvider)
                  .locations
                  .any((l) => l.id == standing);
              if (!stillExists) {
                ref.read(eventSimulatedPositionProvider.notifier).standAt(null);
              }
            },
            onStandAt: (id) =>
                ref.read(eventSimulatedPositionProvider.notifier).standAt(id),
            onOpenClassicView: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const EventView())),
          )
        : null;
    final footerNote = Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Text(
        'Kode rahasia dinonaktifkan otomatis saat event berakhir.',
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 11.5,
          color: AppColors.slateTextLight,
        ),
      ),
    );

    if (screenType == ScreenType.desktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    progressStrip,
                    const SizedBox(height: 28),
                    routeHeader,
                    const SizedBox(height: 14),
                    route,
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ExpeditionSectionTitle(title: 'Cara Menang'),
                    const SizedBox(height: 12),
                    howToWin,
                    const SizedBox(height: 24),
                    const ExpeditionSectionTitle(title: 'Hadiah'),
                    const SizedBox(height: 12),
                    prizeCard,
                    const SizedBox(height: 24),
                    leaderboardHeader,
                    const SizedBox(height: 12),
                    leaderboardPreview,
                    if (demoPanel != null) ...[
                      const SizedBox(height: 24),
                      demoPanel,
                    ],
                  ],
                ),
              ),
            ],
          ),
          footerNote,
        ],
      );
    }

    if (screenType == ScreenType.tablet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          progressStrip,
          const SizedBox(height: 28),
          routeHeader,
          const SizedBox(height: 14),
          route,
          const SizedBox(height: 28),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ExpeditionSectionTitle(title: 'Cara Menang'),
                    const SizedBox(height: 12),
                    howToWin,
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ExpeditionSectionTitle(title: 'Hadiah'),
                    const SizedBox(height: 12),
                    prizeCard,
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          leaderboardHeader,
          const SizedBox(height: 12),
          leaderboardPreview,
          if (demoPanel != null) ...[const SizedBox(height: 28), demoPanel],
          footerNote,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        progressStrip,
        const SizedBox(height: 28),
        routeHeader,
        const SizedBox(height: 14),
        route,
        const SizedBox(height: 28),
        const ExpeditionSectionTitle(title: 'Cara Menang'),
        const SizedBox(height: 12),
        howToWin,
        const SizedBox(height: 28),
        const ExpeditionSectionTitle(title: 'Hadiah'),
        const SizedBox(height: 12),
        prizeCard,
        const SizedBox(height: 28),
        leaderboardHeader,
        const SizedBox(height: 12),
        leaderboardPreview,
        if (demoPanel != null) ...[const SizedBox(height: 28), demoPanel],
        footerNote,
      ],
    );
  }
}
