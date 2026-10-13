import 'package:flutter/material.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';

abstract class ExplorationRouteLauncher {
  void openRoute(BuildContext context, ExplorationDestination destination);
}

class DefaultExplorationRouteLauncher implements ExplorationRouteLauncher {
  const DefaultExplorationRouteLauncher();

  @override
  void openRoute(BuildContext context, ExplorationDestination destination) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Panduan navigasi rute sedang disiapkan.'),
      ),
    );
  }
}
