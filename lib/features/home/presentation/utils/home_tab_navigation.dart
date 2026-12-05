import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';

/// Switches the shell to the tab at [index].
///
/// The shell derives its active tab from the current GoRouter location and
/// re-syncs the view model to that route on the next rebuild. Updating the view
/// model alone is therefore reverted straight away, so the navigation has to go
/// through the router as well to keep the tab durable and the URL correct.
void openHomeTab(BuildContext context, WidgetRef ref, int index) {
  ref.read(homeViewModelProvider.notifier).setNavIndex(index);
  GoRouter.maybeOf(context)?.go(AppRoutes.tabPath(index));
}
