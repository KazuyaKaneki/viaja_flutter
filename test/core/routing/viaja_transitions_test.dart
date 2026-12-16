import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/viaja_transitions.dart';
import 'package:viaja_app/core/theme/app_motion.dart';
import 'package:viaja_app/core/widgets/app_pressable.dart';
import 'package:viaja_app/core/widgets/viaja_animations.dart';

void main() {
  testWidgets('GoRouter forward, modal, scaleFade, and pop transitions work', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.none(),
            child: Builder(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => ctx.push('/detail'),
                      child: const Text('Go Forward'),
                    ),
                    ElevatedButton(
                      onPressed: () => ctx.push('/modal'),
                      child: const Text('Open Modal'),
                    ),
                    ElevatedButton(
                      onPressed: () => ctx.push('/celebrate'),
                      child: const Text('Celebrate'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/detail',
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.forward(),
            child: Builder(
              builder: (ctx) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => ctx.pop(),
                  child: const Text('Detail Back'),
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/modal',
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.modalSlideUp(),
            child: const Scaffold(body: Text('Modal Page')),
          ),
        ),
        GoRoute(
          path: '/celebrate',
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.scaleFade(),
            child: const Scaffold(body: Text('Celebrate Page')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    // Forward transition
    await tester.tap(find.text('Go Forward'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Back'), findsOneWidget);

    // Reverse transition
    await tester.tap(find.text('Detail Back'));
    await tester.pumpAndSettle();
    expect(find.text('Go Forward'), findsOneWidget);

    // Modal slide up
    await tester.tap(find.text('Open Modal'));
    await tester.pumpAndSettle();
    expect(find.text('Modal Page'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    // Scale fade
    await tester.tap(find.text('Celebrate'));
    await tester.pumpAndSettle();
    expect(find.text('Celebrate Page'), findsOneWidget);
  });

  testWidgets('reduced motion respects disableAnimations', (tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.none(),
            child: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => ctx.push('/next'),
                child: const Text('Next'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/next',
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.forward(),
            child: const Scaffold(body: Text('Next Screen')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Next Screen'), findsOneWidget);
  });

  testWidgets('AppNav rapid-tap duplicate guard prevents double push', (
    tester,
  ) async {
    AppNav.resetPushGuard();
    var pushCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                AppNav.pushPage<void>(
                  context,
                  '/same-route',
                  builder: (_) {
                    pushCount++;
                    return const Scaffold(body: Text('Pushed'));
                  },
                );
              },
              child: const Text('Push'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Push'));
    await tester.tap(find.text('Push'));
    await tester.pumpAndSettle();

    expect(pushCount, 1);
  });

  testWidgets(
    'ViajaHero, ViajaStaggeredItem, ViajaCoordinatedReveal, and AppPressable render and dispose cleanly',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const TickerMode(
                  enabled: false,
                  child: ViajaHero(tag: 'dup-tag', child: Text('Hidden Tab')),
                ),
                const ViajaHero(tag: 'dup-tag', child: Text('Active Tab')),
                ViajaStaggeredItem(
                  index: 2,
                  child: AppPressable(
                    releaseCurve: AppMotion.springOut,
                    child: const Text('Pressable Item'),
                  ),
                ),
                ViajaCoordinatedReveal(
                  builder: (context, progress) => FadeTransition(
                    opacity: progress,
                    child: const Text('Revealed'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Hero), findsOneWidget);
      expect(find.text('Active Tab'), findsOneWidget);
      expect(find.text('Pressable Item'), findsOneWidget);
      expect(find.text('Revealed'), findsOneWidget);
    },
  );
}
