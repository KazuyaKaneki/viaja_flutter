import 'package:flutter_riverpod/flutter_riverpod.dart';

class NetworkStatusNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void setOnline(bool isOnline) {
    if (state != isOnline) {
      state = isOnline;
    }
  }
}

/// Reflects recent API reachability: true initially and after HTTP 2xx
/// responses; false after SocketException, http.ClientException, or timeout.
final networkStatusProvider = NotifierProvider<NetworkStatusNotifier, bool>(
  NetworkStatusNotifier.new,
);
