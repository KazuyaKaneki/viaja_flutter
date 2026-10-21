import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExplorationFocusNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void focus(String destinationId) => state = destinationId;

  void clear() => state = null;
}

final explorationFocusDestinationProvider =
    NotifierProvider<ExplorationFocusNotifier, String?>(
      ExplorationFocusNotifier.new,
    );
