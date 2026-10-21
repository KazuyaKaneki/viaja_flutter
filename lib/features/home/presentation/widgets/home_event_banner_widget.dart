import 'package:flutter/material.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/home/domain/models/event_hero_variant.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_card.dart';

extension HomeEventBabakLabels on EventBabak {
  String get displayRoundTitle => roundTitle
      .toLowerCase()
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

class HomeEventBannerWidget extends StatelessWidget {
  final String? locationProgress;
  final String? buttonText;
  final VoidCallback? onAction;
  final EventHeroVariant? variant;

  const HomeEventBannerWidget({
    super.key,
    this.locationProgress,
    this.buttonText,
    this.onAction,
    this.variant,
  });

  @override
  Widget build(BuildContext context) {
    return EventHeroCard(
      placement: EventHeroPlacement.home,
      variant: variant,
      locationProgress: locationProgress,
      buttonText: buttonText,
      onAction: onAction,
    );
  }
}
