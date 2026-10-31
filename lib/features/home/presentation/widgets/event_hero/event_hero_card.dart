import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/home/domain/models/event_hero_variant.dart';
import 'package:viaja_app/features/home/presentation/view_models/event_hero_variant_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_data.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_postcard.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_poster.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_ticket.dart';

class EventHeroCard extends ConsumerWidget {
  final EventHeroPlacement placement;
  final EventHeroVariant? variant;
  final String? locationProgress;
  final String? buttonText;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry margin;

  const EventHeroCard({
    super.key,
    required this.placement,
    this.variant,
    this.locationProgress,
    this.buttonText,
    this.onAction,
    this.margin = const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventState = ref.watch(eventViewModelProvider);
    if (!eventState.hasEvent) return const SizedBox.shrink();
    final EventHeroVariant selected =
        variant ??
        ref.watch(
          eventHeroVariantProvider.select((s) => s.variantFor(placement)),
        );
    final data = EventHeroData.fromState(
      eventState,
      progressOverride: locationProgress,
      actionOverride: buttonText,
    );
    final action = onAction ?? () => openEventView(context);
    final tone = placement == EventHeroPlacement.home
        ? EventHeroTone.light
        : EventHeroTone.dark;
    final showRewardBadge = placement == EventHeroPlacement.hubMisi;

    final Widget card;
    switch (selected) {
      case EventHeroVariant.poster:
        card = EventHeroPoster(
          data: data,
          onAction: action,
          showRewardBadge: showRewardBadge,
        );
      case EventHeroVariant.ticket:
        card = EventHeroTicket(data: data, onAction: action);
      case EventHeroVariant.postcard:
        card = EventHeroPostcard(
          data: data,
          onAction: action,
          tone: tone,
          showRewardBadge: showRewardBadge,
        );
    }

    return Padding(
      padding: margin,
      child: Semantics(
        container: true,
        label: 'Event ${data.title}',
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: action,
            child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(
              key: ValueKey('event-hero-${selected.name}'),
              child: card,
            ),
          ),
          ),
        ),
      ),
    );
  }
}
