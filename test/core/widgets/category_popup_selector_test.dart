import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/category_names_provider.dart';
import 'package:viaja_app/core/data/category_visuals.dart';
import 'package:viaja_app/core/widgets/category_popup_selector.dart';

void main() {
  const options = [
    CategoryPopupOption(value: 'alam', label: 'Alam & Gunung'),
    CategoryPopupOption(value: 'budaya', label: 'Budaya & Sejarah'),
    CategoryPopupOption(value: 'pantai', label: 'Pantai'),
  ];

  testWidgets('single-select shows placeholder, errorText, and selects item', (
    tester,
  ) async {
    List<String> selected = const [];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CategoryPopupSelector<String>(
              options: options,
              selectedValues: selected,
              allLabel: 'Pilih kategori',
              errorText: selected.isEmpty ? 'Wajib dipilih' : null,
              onChanged: (values) => setState(() => selected = values),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Pilih kategori'), findsOneWidget);
    expect(find.text('Wajib dipilih'), findsOneWidget);

    await tester.tap(find.text('Pilih kategori'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Budaya & Sejarah'));
    await tester.pumpAndSettle();

    expect(selected, ['budaya']);
    expect(find.text('Budaya & Sejarah'), findsOneWidget);
    expect(find.text('Wajib dipilih'), findsNothing);
  });

  testWidgets('multi-select picks multiple items and resets via allLabel', (
    tester,
  ) async {
    List<String> selected = const [];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CategoryPopupSelector<String>(
              options: options,
              selectedValues: selected,
              allLabel: 'Semua Kategori',
              multiSelect: true,
              onChanged: (values) => setState(() => selected = values),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Semua Kategori'), findsOneWidget);

    await tester.tap(find.text('Semua Kategori'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alam & Gunung'));
    await tester.tap(find.text('Pantai'));
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();

    expect(selected, containsAll(['alam', 'pantai']));
    expect(find.text('2 kategori dipilih'), findsOneWidget);

    await tester.tap(find.text('2 kategori dipilih'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Semua Kategori'));
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();

    expect(selected, isEmpty);
    expect(find.text('Semua Kategori'), findsOneWidget);
  });

  testWidgets('compact mode opens popup menu and selects option', (
    tester,
  ) async {
    List<String> selected = const [];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CategoryPopupSelector<String>(
              options: options,
              selectedValues: selected,
              allLabel: 'Semua',
              compact: true,
              onChanged: (values) => setState(() => selected = values),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.filter_alt_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pantai'));
    await tester.pumpAndSettle();

    expect(selected, ['pantai']);
  });

  testWidgets('shows Tidak ada kategori when options are empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategoryPopupSelector<String>(
            options: const [],
            selectedValues: const [],
            allLabel: 'Pilih kategori',
            onChanged: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pilih kategori'));
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada kategori'), findsOneWidget);
  });

  testWidgets('renders matching category icons for all 15 canonical categories', (
    tester,
  ) async {
    final allOptions = [
      for (final name in kCanonicalDestinationCategoryNames)
        CategoryPopupOption(value: name, label: name),
    ];
    List<String> selected = const ['Hutan Lindung & Rimba'];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CategoryPopupSelector<String>(
              options: allOptions,
              selectedValues: selected,
              allLabel: 'Semua',
              onChanged: (values) => setState(() => selected = values),
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.forest_rounded), findsOneWidget);

    await tester.tap(find.text('Hutan Lindung & Rimba'));
    await tester.pumpAndSettle();

    for (final name in kCanonicalDestinationCategoryNames) {
      final visual = resolveCategoryVisual(name);
      expect(find.byIcon(visual.icon), findsWidgets);
    }
  });
}
