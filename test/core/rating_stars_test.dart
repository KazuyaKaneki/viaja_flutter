import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/rating_stars.dart';

void main() {
  test('each star is filled by its share of the rating', () {
    List<double> fills(double rating) => [
      for (var i = 0; i < RatingStars.starCount; i++)
        RatingStars.fillOf(rating, i),
    ];

    expect(fills(4), [1, 1, 1, 1, 0]);
    expect(fills(4.5), [1, 1, 1, 1, 0.5]);
    expect(fills(0), [0, 0, 0, 0, 0]);
    expect(fills(5), [1, 1, 1, 1, 1]);
    expect(fills(3.3)[3], closeTo(0.3, 0.0001));
  });

  testWidgets('4.0 shows four bright stars and one dim star', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: RatingStars(rating: 4))),
      ),
    );

    final colors = tester
        .widgetList<Icon>(find.byIcon(Icons.star_rounded))
        .map((icon) => icon.color)
        .toList();
    expect(colors.where((c) => c == AppColors.rewardAmber), hasLength(4));
    expect(colors.where((c) => c == AppColors.slateBorderLight), hasLength(1));
    expect(find.bySemanticsLabel('Rating 4.0 dari 5'), findsOneWidget);
  });

  testWidgets('a partial star draws a dim star under a clipped bright one', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: RatingStars(rating: 2.5))),
      ),
    );

    // 2 bright + 1 dim/bright pair + 2 dim.
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(6));
    final partial = tester.widget<Align>(
      find.descendant(of: find.byType(ClipRect), matching: find.byType(Align)),
    );
    expect(partial.widthFactor, 0.5);
  });
}
