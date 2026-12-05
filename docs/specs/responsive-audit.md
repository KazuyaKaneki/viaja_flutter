# Responsive Audit — Tablet & Desktop

Audit of the existing tablet/desktop implementation across `lib/features`.
Legend: ✅ good · 🟡 works but needs tuning · 🔴 needs a real wide layout

## Verdict

The infrastructure is in place and adoption is high: almost every page uses
`ResponsiveLayout` / `ResponsiveCenter`, and all 48 `showModalBottomSheet`
calls pass `constraints` (verified). The weak spot is not coverage, it is
**composition**: many pages are still “mobile widgets centred and stretched”
rather than widgets designed for a wide canvas.

Breakpoints used: `mobile < 600`, `tablet 600–1023`, `desktop >= 1024`,
`wideDesktop >= 1360` (`lib/core/responsive/responsive_layout.dart:10`).

## Scorecard by area

| Area | Tablet | Desktop | Notes |
|---|---|---|---|
| App shell / navigation | ✅ | ✅ | Collapsed rail with labels on tablet, extended rail on desktop (`main_navigation_scaffold.dart:139`) |
| Auth / onboarding | ✅ | ✅ | True desktop split layout, centred form on tablet (`auth_components.dart:27`) |
| Journey | ✅ | ✅ | Real 3-tier reflow, not just centring (`journey_view.dart:99`) |
| Streak | ✅ | ✅ | Same quality as Journey (`streak_view.dart:102`) |
| Feeds | ✅ | ✅ | 720 px centred feed column, story viewer capped at 460 px |
| Destination detail | ✅ | ✅ | 5:6 two-pane desktop layout (`destination_detail_view.dart:88`) |
| Gallery / badges / followers | ✅ | ✅ | Adaptive `gridColumns` grids |
| Event prize / leaderboard | ✅ | ✅ | 6:5 layout, 960 px cap |
| Exploration list | ✅ | ✅ | 2/3-column card grid (`exploration_list_view.dart:641`) |
| Exploration map | 🟡 | 🟡 | Side panel appears at 600 px with a fixed 360 px width → map gets ~220 px |
| Home | 🔴 | 🔴 | Widgets are mobile-only; only re-arranged into rows |
| Hub Misi | 🟡 | 🟡 | Page is capped at 1120 but hero/stat/daily cards stretch full width |
| Profile | 🟡 | ✅ | Two-pane starts at 600 px → ~266 px columns on small tablets |
| Event view | 🟡 | 🟡 | Single carousel/list stretched to 1080 px |
| Dialogs / sheets | ✅ | ✅ | `sheetConstraints` / `dialogConstraints` used consistently |
| Desktop interactions | 🔴 | 🔴 | No hover cursors, keyboard shortcuts, or visible refresh action |

## What is already good (keep this)

1. **App shell** — `NavigationRail` at >= 600 and extended rail at >= 1024 is the right pattern.
2. **Auth** — split hero/form at desktop, 540 px centred form at tablet is exactly correct.
3. **Journey & Streak** — they re-compose cards for tablet and desktop instead of only centring. This is the reference pattern for the rest of the app.
4. **Feeds** — a 720 px reading column is the correct desktop social-feed pattern; stories capped at 460 px on wide screens is also correct (`feed_story_view.dart:663`).
5. **Destination detail** — 5:6 two-pane with about/facilities/reviews on the right.
6. **Exploration list** — responsive 1/2/3-column grid with card margins.
7. **Sheets/dialogs** — 48/48 bottom sheets constrained; this avoids full-width sheets on desktop.
8. **Event prize** — 6:5 desktop split; leaderboard capped at 960.
9. **Gallery / badges / followers** — adaptive cross-axis counts.
10. **Onboarding / welcome / splash** — desktop variants with sensible max widths.

## Needs improvement — ordered by impact

### P0 — visible layout defects on tablet/desktop

#### 1. Home widgets are not adaptive (`lib/features/home`)
`HomeMainView` only groups mobile widgets into `Row`s. None of the home cards
react to width. Concrete issues:

- `HomeRecommendationsWidget` is a fixed `198×244` horizontal rail
  (`home_recommendations_widget.dart:218`, `home_recommendation_card_widget.dart:8`).
  On desktop it should become a 4-column grid; keep the rail below 1024.
- `HomeFriendsWidget` is a fixed `106`-high horizontal story rail
  (`home_friends_widget.dart:70`). On desktop it leaves a large empty strip.
- `HomeNearbyMapWidget` has a fixed `height: 170`
  (`home_nearby_map_widget.dart:105`). On a 1200-wide two-pane it is a thin
  strip; use `aspectRatio` or 220–320 depending on width.
- `DailyMissionSection` is a single-column card
  (`daily_mission_section.dart:86`). On desktop put progress + bonus beside
  the mission list.
- Two-up pairing starts at 600 px
  (`home_main_view.dart:52`) → two ~300 px cards at exactly 600 px. Gate
  two-up at ~840 px, or use a `Wrap`/grid with a minimum tile width.
- All inner sections still use hard-coded `horizontal: 20`
  (recommendations, friends, nearby map, daily mission) instead of
  `ResponsiveLayout.horizontalPadding(context)`.

#### 2. Exploration side panels appear too early with a fixed width
- `exploration_main_view.dart:609` → `isWide = >= 600`, `sidePanelWidth = 360/420`.
  At 600 px the map is ~224 px wide.
- Same pattern in `exploration_active_mission_view.dart:309` and
  `exploration_navigation_view.dart:472` (380 px panel on tablet).

Fix: only use a side panel when the **available** width is >= ~900, and size it
relative to the pane, e.g. `(constraints.maxWidth * 0.4).clamp(320, 420)`.
Between 600–899, keep the bottom-sheet behaviour.

#### 3. Profile two-pane starts at 600 px
`profile_main_view.dart:150` splits into two equal columns at 600 px. With
24 px padding + 20 px gap each column is ~266 px, while the stats card still
lays out four `Expanded` tiles and the gallery is locked to 3 columns
(`profile_stats_card.dart:60`, `profile_gallery_preview.dart:41`).
Fix: two-pane at >= 900 px; below that use a single 720 px centred column.

#### 4. Event view stretches one card to 1080 px
`event_view.dart:118` caps at 1080, and the carousel is a single
full-width `PageView` (`event_carousel_section.dart:64`). On desktop this is
either a very large card or a lot of unused space.
Fix: cap the carousel at ~720 px, or make it a two-pane screen (carousel +
location info/leaderboard). `EventListSection` is also a single column at
1080 px (`event_list_section.dart:26`) — use 2 columns at desktop.

### P1 — responsive architecture and consistency

#### 5. `ResponsiveLayout.of` uses the screen, not the pane
`responsive_layout.dart:20` reads `MediaQuery.sizeOf`. Inside a 420 px side
panel on a 1280 px screen, `isDesktop` is still true. This is why the
exploration panels are hard to get right.
Add a constraints-based variant and prefer it inside panes:

```dart
static ScreenType fromConstraints(BoxConstraints c) =>
    fromWidth(c.maxWidth);

// usage inside LayoutBuilder:
final localType = ResponsiveLayout.fromWidth(constraints.maxWidth);
```

Keep the `MediaQuery` version only for decisions that genuinely depend on the
whole window (navigation shell, sheets).

#### 6. Breakpoint model is too coarse for composition
600 px is a navigation breakpoint, not a two-column breakpoint. Recommend:

| Token | Min width | Used for |
|---|---|---|
| compact | 0 | bottom nav, single column |
| medium | 600 | side rail, bottom-sheet detail |
| expanded | 900 | two-pane content (profile, event, exploration) |
| large | 1200 | 3–4 column grids, data-dense pages |
| wide | 1360 | max-width expansion / 4+ columns |

`wideDesktopBreakpoint` is already defined but only used once
(`exploration_photo_gallery_view.dart:165`) — either use it consistently or
drop it.

#### 7. Hub Misi composition
`hub_misi_view.dart:76` caps at 1120 px, but `HubLeagueHeroCard` and
`HubWeeklyStatCards` (`hub_misi_hero_cards.dart:534`) are mobile cards
stretched full width, and `DailyMissionSection` is single column.
Suggest on desktop: league hero + weekly stats side by side, then event hero,
then a 2-column daily/regional mission area. The regional mission grid itself
(`hub_misi_view.dart:478`) is already correct.

#### 8. Desktop interaction polish
There are no `Shortcuts`/`CallbackShortcuts`, no `MouseRegion` hover cursors
and no `Scrollbar` anywhere in `lib` (verified). Add:
- `Esc` to close detail panels/sheets, arrow keys for feed/story navigation.
- `SystemMouseCursors.click` on custom `InkWell` cards and nav items.
- A visible refresh button for tabs that rely on `RefreshIndicator`
  (pull-to-refresh is touch-only).
- Desktop `ScrollConfiguration` so mouse drag can scroll horizontal rails if
  you keep them.

#### 9. Nested pull-to-refresh on Feeds
`MainNavigationScaffold` wraps every tab in a `RefreshIndicator`
(`main_navigation_scaffold.dart:70`), while `FeedsMainView` already has its own
`Scaffold` + `RefreshIndicator` (`feeds_main_view.dart:44`). That can show two
spinners. Remove the outer wrapper for the Feeds tab (or remove the inner one).

### P2 — quality and scale

#### 10. Eager grid rows in Exploration list
`exploration_list_view.dart:669` builds every row up front inside a
`ListView` children list. With many destinations this is not lazy. Convert to
`CustomScrollView` + `SliverGrid`, or a `ListView.builder` of rows.

#### 11. Test coverage for wide layouts
Only three web smoke tests exist, all at 1280×800
(`test/features/qa/viaja_web_smoke_test.dart:21`). Add a size matrix:

```dart
for (final size in const [
  Size(600, 900),   // tablet portrait
  Size(768, 1024),  // tablet
  Size(1024, 768),  // small desktop
  Size(1440, 900),  // desktop
]) {
  testWidgets('no overflow at $size', (tester) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    // pump the page with mocked providers
    expect(tester.takeException(), isNull);
  });
}
```

Add at least one golden per tab at 768 and 1280.

#### 12. Padding consistency
`ResponsiveLayout.horizontalPadding` returns 16/24/32, but many sections use
`20` directly. Standardise section padding so desktop does not look uneven
between Home widgets and page-level content.

#### 13. Wide-screen max widths
Most pages cap at 1120–1200. That is fine for reading, but data-dense pages
(admin queues, journey stats, event leaderboard) can use 1280–1360 on
`wideDesktop`. Do this intentionally, not by stretching cards.

## Quick-win checklist

- [x] Home: recommendations rail → grid at >= 900 (3 columns, 4 above 1180)
- [x] Home: map height responsive; two-up threshold 900
- [x] Home: replace fixed 20 px inner padding with `horizontalPadding`
- [x] Exploration: side panel only >= 900; width clamp(320, 420)
- [x] Profile: two-pane only >= 900
- [x] Event: cap carousel at 760; 2-col event list
- [x] Hub Misi: pair league/stat cards on desktop
- [x] Add `fromConstraints` helper + use inside panes
- [x] Add keyboard shortcuts + refresh button + desktop scroll behavior
- [x] Remove nested `RefreshIndicator` on Feeds
- [x] Add 600/768/1024/1440 widget tests

## Implementation notes

- Breakpoints (`lib/core/responsive/responsive_layout.dart`): `twoPaneBreakpoint = 900`,
  `largeBreakpoint = 1200`, plus `fromConstraints`, `isTwoPaneWidth`,
  `horizontalPaddingFor`, `sidePanelWidth` and `mapPreviewHeight`.
- Desktop scroll behavior lives in `lib/core/responsive/app_scroll_behavior.dart`
  and is applied through `MaterialApp.scrollBehavior`.
- Shell shortcuts: `Ctrl+1..5` switch tabs, `F5` refreshes the active tab,
  `Esc` returns to Home (ignored while editing text). The side rail also has an
  explicit refresh action because pull-to-refresh is touch-only.
- Wide-layout regression tests live in
  `test/features/qa/responsive_layout_wide_test.dart`.

