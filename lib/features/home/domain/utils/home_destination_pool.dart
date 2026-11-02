import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';

/// Destinations Beranda may show out of everything Eksplorasi knows.
///
/// With sample data off that is all of them. With sample data on, the fixed
/// catalog stays as the sample list, and destinations from the server (such
/// as approved contributions) are added to it; other built-in demo spots
/// stay out.
List<ExplorationDestination> homeDestinationPool(
  Iterable<ExplorationDestination> all,
) {
  if (!SampleData.enabled) return all.toList();
  return [
    for (final d in all)
      if (d.serverId != null || DestinationCatalog.byId(d.id) != null) d,
  ];
}
