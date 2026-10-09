import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/main.dart';

void main() {
  testWidgets('App smoke test loads SplashView', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    expect(find.text('Viaja!'), findsOneWidget);
  });
}
