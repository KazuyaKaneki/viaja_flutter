import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/routing/app_deep_link_handler.dart';

void main() {
  test('AppDeepLinkHandler.parseUri parses viaja:// and https:// share links', () {
    final postCustom = AppDeepLinkHandler.parseUri(
      Uri.parse('viaja://share/feeds/42'),
    );
    expect(postCustom?.type, 'feeds');
    expect(postCustom?.id, '42');

    final userHttps = AppDeepLinkHandler.parseUri(
      Uri.parse('https://pbl2601ikd04.informatikapolines.id/share/u/rakhuy'),
    );
    expect(userHttps?.type, 'u');
    expect(userHttps?.id, 'rakhuy');

    final dest = AppDeepLinkHandler.parseUri(
      Uri.parse('https://pbl2601ikd04.informatikapolines.id/share/destinations/srv-7'),
    );
    expect(dest?.type, 'destinations');
    expect(dest?.id, 'srv-7');

    final event = AppDeepLinkHandler.parseUri(
      Uri.parse('viaja://share/events/babak-1'),
    );
    expect(event?.type, 'events');
    expect(event?.id, 'babak-1');

    expect(
      AppDeepLinkHandler.parseUri(Uri.parse('https://pbl2601ikd04.informatikapolines.id/login')),
      isNull,
    );
  });
}
