import 'package:flutter_riverpod/flutter_riverpod.dart';

class EventReminderViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  bool toggle() {
    state = !state;
    return state;
  }
}

final eventReminderProvider = NotifierProvider<EventReminderViewModel, bool>(
  EventReminderViewModel.new,
);
