import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/domain/models/event_hero_variant.dart';

class EventHeroVariantState {
  final EventHeroVariant home;
  final EventHeroVariant hubMisi;

  const EventHeroVariantState({
    this.home = EventHeroVariant.ticket,
    this.hubMisi = EventHeroVariant.ticket,
  });

  EventHeroVariant variantFor(EventHeroPlacement placement) {
    switch (placement) {
      case EventHeroPlacement.home:
        return home;
      case EventHeroPlacement.hubMisi:
        return hubMisi;
    }
  }

  EventHeroVariantState copyWith({
    EventHeroVariant? home,
    EventHeroVariant? hubMisi,
  }) {
    return EventHeroVariantState(
      home: home ?? this.home,
      hubMisi: hubMisi ?? this.hubMisi,
    );
  }
}

class EventHeroVariantViewModel extends Notifier<EventHeroVariantState> {
  @override
  EventHeroVariantState build() => const EventHeroVariantState();

  void setVariant(EventHeroPlacement placement, EventHeroVariant variant) {
    switch (placement) {
      case EventHeroPlacement.home:
        state = state.copyWith(home: variant);
      case EventHeroPlacement.hubMisi:
        state = state.copyWith(hubMisi: variant);
    }
  }

  void reset() {
    state = const EventHeroVariantState();
  }
}

final eventHeroVariantProvider =
    NotifierProvider<EventHeroVariantViewModel, EventHeroVariantState>(
      EventHeroVariantViewModel.new,
    );
