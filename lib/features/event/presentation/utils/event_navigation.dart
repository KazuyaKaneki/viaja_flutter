import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';

const String eventFocusPrefix = 'event:';

String eventFocusId(String locationId) => '$eventFocusPrefix$locationId';

String? eventLocationIdFromFocus(String? focusId) {
  if (focusId == null || !focusId.startsWith(eventFocusPrefix)) return null;
  return focusId.substring(eventFocusPrefix.length);
}

void navigateToEventLocation(
  BuildContext context,
  WidgetRef ref,
  String locationId,
) {
  ref
      .read(explorationFocusDestinationProvider.notifier)
      .focus(eventFocusId(locationId));
  ref.read(homeViewModelProvider.notifier).setNavIndex(1);
  Navigator.of(context).popUntil((route) => route.isFirst);
}
