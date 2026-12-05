import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/features/event/presentation/views/event_empty_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_expedition_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_speed_leaderboard_view.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_leaderboard_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_prize_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_scanner_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_carousel_section.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_header_widget.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_join_dialog.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_list_section.dart';

enum EventPageVariant { expedition, classic }

class EventPageVariantNotifier extends Notifier<EventPageVariant> {
  @override
  EventPageVariant build() => EventPageVariant.expedition;

  void select(EventPageVariant variant) => state = variant;
}

final eventPageVariantProvider =
    NotifierProvider<EventPageVariantNotifier, EventPageVariant>(
      EventPageVariantNotifier.new,
    );

Widget eventLeaderboardPage(BuildContext context) {
  final variant = ProviderScope.containerOf(context)
      .read(eventPageVariantProvider);
  return variant == EventPageVariant.expedition
      ? const EventSpeedLeaderboardView()
      : const EventLeaderboardView();
}

void openEventView(BuildContext context) {
  final container = ProviderScope.containerOf(context);
  final variant = container.read(eventPageVariantProvider);
  final eventState = container.read(eventViewModelProvider);
  final hasEvent = eventState.hasEvent;
  // "Ikuti Event" asks for confirmation first; the page opens on the next tap.
  if (eventState.joinStatus == EventJoinStatus.canJoin) {
    EventJoinDialog.show(context);
    return;
  }
  // Announced events have not started yet: notify the user.
  if (eventState.joinStatus == EventJoinStatus.notStarted) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          'Event belum dimulai (${eventState.untilStartFormatted}).',
        ),
      ),
    );
    return;
  }
  // Finished event: if completed & bonus not claimed, go to prize view to claim;
  // otherwise open leaderboard when server-backed.
  if (eventState.joinStatus == EventJoinStatus.ended &&
      eventState.isServerBacked) {
    final canClaimBonus =
        eventState.serverJoined && !eventState.activeBabak.bonusClaimed;
    AppNav.push(
      context,
      canClaimBonus ? AppRoutes.eventPrize : AppRoutes.eventLeaderboard,
      fallback: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => canClaimBonus
              ? const EventPrizeView()
              : eventLeaderboardPage(context),
        ),
      ),
    );
    return;
  }
  AppNav.push(
    context,
    AppRoutes.events,
    fallback: () => Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => !hasEvent
            ? const EventEmptyView()
            : variant == EventPageVariant.expedition
            ? const EventExpeditionView()
            : const EventView(),
      ),
    ),
  );
}

class EventView extends ConsumerWidget {
  const EventView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(eventViewModelProvider);
    final viewModel = ref.read(eventViewModelProvider.notifier);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.eventBackgroundDark,
        body: SafeArea(
          child: Column(
            children: [
              EventHeaderWidget(
                roundTitle: state.activeBabak.roundTitle,
                title: state.activeBabak.title,
                subtitle: state.activeBabak.subtitle,
                isListView: state.isListView,
                onToggleView: viewModel.toggleViewMode,
                onOpenPrize: () {
                  AppNav.push(
                    context,
                    AppRoutes.eventPrize,
                    fallback: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const EventPrizeView()),
                    ),
                  );
                },
              ),
              Expanded(
                child: ResponsiveCenter(
                  maxWidth: state.isListView ? 1120 : 760,
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await viewModel.refreshFromServer();
                    },
                    child: state.isListView
                        ? EventListSection(
                            locations: state.locations,
                            currentUserEntry: state.currentUserEntry,
                            isEventCompleted:
                                state.activeBabak.status ==
                                EventStatus.completed,
                            onScan: (loc) async {
                              if (!await ensureEventJoined(context)) return;
                              if (!context.mounted) return;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      EventScannerView(locationId: loc.id),
                                ),
                              );
                            },
                            onOpenLeaderboard: () {
                              AppNav.push(
                                context,
                                AppRoutes.eventLeaderboard,
                                fallback: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const EventLeaderboardView(),
                                  ),
                                ),
                              );
                            },
                          )
                        : CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              SliverFillRemaining(
                                hasScrollBody: true,
                                child: EventCarouselSection(
                                  locations: state.locations,
                                  initialIndex: state.selectedLocationIndex,
                                  isEventCompleted:
                                      state.activeBabak.status ==
                                      EventStatus.completed,
                                  onPageChanged: (idx) {
                                    if (idx >= 0 &&
                                        idx < state.locations.length) {
                                      viewModel.selectLocation(
                                        state.locations[idx].id,
                                      );
                                    }
                                  },
                                  onScan: (loc) async {
                                    if (!await ensureEventJoined(context)) {
                                      return;
                                    }
                                    if (!context.mounted) return;
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => EventScannerView(
                                          locationId: loc.id,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
