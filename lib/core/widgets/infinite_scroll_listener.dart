import 'package:flutter/widgets.dart';

/// Invokes [onLoadMore] once the user approaches the end of a scrollable.
///
/// The owner of the data keeps the loading and next-page state. This makes the
/// widget safe to reuse with any paginated API without duplicate requests.
class InfiniteScrollListener extends StatelessWidget {
  final Widget child;
  final bool hasMore;
  final bool isLoading;
  final Future<void> Function() onLoadMore;
  final double remainingExtentThreshold;

  const InfiniteScrollListener({
    super.key,
    required this.child,
    required this.hasMore,
    required this.isLoading,
    required this.onLoadMore,
    this.remainingExtentThreshold = 320,
  });

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 ||
        !hasMore ||
        isLoading ||
        notification.metrics.extentAfter > remainingExtentThreshold) {
      return false;
    }
    onLoadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollNotification>(
    onNotification: _onScroll,
    child: child,
  );
}
