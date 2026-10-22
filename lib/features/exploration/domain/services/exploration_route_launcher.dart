import 'package:flutter/material.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_navigation_view.dart';

abstract class ExplorationRouteLauncher {
  void openRoute(BuildContext context, ExplorationDestination destination);
}

class DefaultExplorationRouteLauncher implements ExplorationRouteLauncher {
  const DefaultExplorationRouteLauncher();

  @override
  void openRoute(BuildContext context, ExplorationDestination destination) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExplorationNavigationView(destination: destination),
      ),
    );
  }
}
