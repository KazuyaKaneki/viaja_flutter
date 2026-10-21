import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExplorationEventPinNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String locationId) => state = locationId;

  void clear() => state = null;
}

final explorationSelectedEventPinProvider =
    NotifierProvider<ExplorationEventPinNotifier, String?>(
      ExplorationEventPinNotifier.new,
    );
