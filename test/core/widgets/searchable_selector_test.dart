import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/widgets/category_popup_selector.dart';
import 'package:viaja_app/core/widgets/searchable_selector.dart';

void main() {
  const sampleOptions = [
    SearchableSelectorOption<int>(
      value: 1,
      label: 'Candi Borobudur',
      subtitle: 'Magelang, Jawa Tengah',
      icon: Icons.place_outlined,
    ),
    SearchableSelectorOption<int>(
      value: 2,
      label: 'Gunung Bromo',
      subtitle: 'Probolinggo, Jawa Timur',
      icon: Icons.place_outlined,
    ),
    SearchableSelectorOption<int>(
      value: 3,
      label: 'Pantai Parangtritis',
      subtitle: 'Bantul, DIY',
      icon: Icons.place_outlined,
    ),
  ];

  const categoryOptions = [
    CategoryPopupOption<int>(value: 1, label: 'Alam'),
    CategoryPopupOption<int>(value: 2, label: 'Budaya'),
    CategoryPopupOption<int>(value: 3, label: 'Kuliner'),
  ];

  Widget buildHarness({
    required Size size,
    int? initialValue,
    ValueChanged<int>? onChanged,
  }) {
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SearchableSelectorField<int>(
                  fieldKey: const ValueKey('test-searchable-selector'),
                  value: initialValue,
                  title: 'Pilih Destinasi',
                  placeholder: 'Pilih destinasi',
                  searchHint: 'Cari destinasi…',
                  emptyMessage: 'Destinasi tidak ditemukan',
                  options: sampleOptions,
                  onChanged: onChanged ?? (_) {},
                ),
                const SizedBox(height: 16),
                CategoryPopupSelector<int>(
                  options: categoryOptions,
                  selectedValues: const [],
                  allLabel: 'Semua kategori',
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('mobile view opens usable bottom sheet with search and select', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    int? selected;
    await tester.pumpWidget(
      buildHarness(
        size: const Size(390, 844),
        onChanged: (v) => selected = v,
      ),
    );

    await tester.tap(find.byKey(const ValueKey('test-searchable-selector')));
    await tester.pumpAndSettle();

    // Mobile uses BottomSheet, not Dialog
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Candi Borobudur'), findsOneWidget);
    expect(find.text('Gunung Bromo'), findsOneWidget);

    // Search filters by subtitle (region) case-insensitively
    await tester.enterText(find.byType(TextField), 'jawa timur');
    await tester.pumpAndSettle();
    expect(find.text('Gunung Bromo'), findsOneWidget);
    expect(find.text('Candi Borobudur'), findsNothing);

    // Empty state
    await tester.enterText(find.byType(TextField), 'tidak ada');
    await tester.pumpAndSettle();
    expect(find.text('Destinasi tidak ditemukan'), findsOneWidget);

    // Clear search and select
    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Candi Borobudur'));
    await tester.pumpAndSettle();

    expect(selected, 1);
    expect(find.byType(BottomSheet), findsNothing);

    // CategoryPopupSelector also uses BottomSheet on mobile
    await tester.tap(find.text('Pilih kategori'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('tablet/desktop view opens popup dialog with search and select', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    int? selected;
    await tester.pumpWidget(
      buildHarness(
        size: const Size(1024, 800),
        onChanged: (v) => selected = v,
      ),
    );

    await tester.tap(find.byKey(const ValueKey('test-searchable-selector')));
    await tester.pumpAndSettle();

    // Desktop/Tablet uses Dialog popup, not BottomSheet
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);

    await tester.enterText(find.byType(TextField), 'Bromo');
    await tester.pumpAndSettle();
    expect(find.text('Gunung Bromo'), findsOneWidget);
    expect(find.text('Candi Borobudur'), findsNothing);

    await tester.tap(find.text('Gunung Bromo'));
    await tester.pumpAndSettle();

    expect(selected, 2);
    expect(find.byType(Dialog), findsNothing);

    // CategoryPopupSelector also uses Dialog popup on desktop
    await tester.tap(find.text('Pilih kategori'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets(
    'remote paginated selector loads pages on scroll, deduplicates, retries errors, and resets on debounced search',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final calls = <(String, int)>[];
      var failPage2 = true;
      int? selected;

      Future<SearchableSelectorPage<int>> loadPage(
        String query,
        int page,
      ) async {
        calls.add((query, page));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        if (query == 'bromo') {
          return const SearchableSelectorPage(
            items: [
              SearchableSelectorOption(value: 99, label: 'Gunung Bromo'),
            ],
            hasMore: false,
          );
        }
        if (page == 1) {
          return SearchableSelectorPage(
            items: [
              for (var i = 1; i <= 15; i++)
                SearchableSelectorOption(value: i, label: 'Destinasi $i'),
            ],
            hasMore: true,
          );
        }
        if (page == 2) {
          if (failPage2) {
            failPage2 = false;
            throw Exception('Network timeout');
          }
          return const SearchableSelectorPage(
            items: [
              // Include duplicate id 15 to verify cross-page deduplication
              SearchableSelectorOption(value: 15, label: 'Destinasi 15'),
              SearchableSelectorOption(value: 16, label: 'Destinasi 16'),
            ],
            hasMore: false,
          );
        }
        return const SearchableSelectorPage(items: [], hasMore: false);
      }

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: Scaffold(
              body: SearchableSelectorField<int>(
                fieldKey: const ValueKey('remote-selector'),
                value: null,
                title: 'Pilih Destinasi',
                placeholder: 'Pilih destinasi',
                loadPage: loadPage,
                onChanged: (v) => selected = v,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('remote-selector')));
      await tester.pumpAndSettle();

      expect(calls, [('', 1)]);
      expect(find.text('Destinasi 1'), findsOneWidget);

      // Scroll to bottom -> triggers page 2 which fails first
      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();

      expect(calls, [('', 1), ('', 2)]);
      // Existing items preserved + retry button shown
      expect(find.text('Gagal memuat. Coba lagi'), findsOneWidget);

      // Retry page 2 -> succeeds and deduplicates Destinasi 15
      await tester.ensureVisible(find.text('Gagal memuat. Coba lagi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gagal memuat. Coba lagi'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Destinasi 16'));
      await tester.pumpAndSettle();
      expect(find.text('Destinasi 16'), findsOneWidget);
      expect(find.text('Destinasi 15'), findsOneWidget);

      // Search debounces and resets to page 1
      await tester.enterText(find.byType(TextField), 'bromo');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(calls.last, ('bromo', 1));
      expect(find.text('Gunung Bromo'), findsOneWidget);

      await tester.tap(find.text('Gunung Bromo'));
      await tester.pumpAndSettle();
      expect(selected, 99);
    },
  );
}
