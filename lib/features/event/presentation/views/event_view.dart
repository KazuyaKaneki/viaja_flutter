import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_leaderboard_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_prize_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_scanner_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_carousel_section.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_header_widget.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_list_section.dart';

void openEventView(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const EventView(),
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
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EventPrizeView(),
                    ),
                  );
                },
              ),
              Expanded(
                child: state.isListView
                    ? EventListSection(
                        locations: state.locations,
                        currentUserEntry: state.currentUserEntry,
                        isEventCompleted:
                            state.activeBabak.status == EventStatus.completed,
                        onScan: (loc) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => EventScannerView(
                                locationId: loc.id,
                              ),
                            ),
                          );
                        },
                        onOpenLeaderboard: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const EventLeaderboardView(),
                            ),
                          );
                        },
                      )
                    : EventCarouselSection(
                        locations: state.locations,
                        initialIndex: state.selectedLocationIndex,
                        isEventCompleted:
                            state.activeBabak.status == EventStatus.completed,
                        onPageChanged: (idx) {
                          if (idx >= 0 && idx < state.locations.length) {
                            viewModel.selectLocation(state.locations[idx].id);
                          }
                        },
                        onScan: (loc) {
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
    );
  }
}
