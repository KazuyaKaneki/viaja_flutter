import 'package:viaja_app/core/utils/app_share_links.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';

class ExplorationShareText {
  const ExplorationShareText._();

  static String build(ExplorationDestination destination) {
    final location = destination.address.trim();
    final buffer = StringBuffer(destination.name);
    if (location.isNotEmpty) {
      buffer.write(' · $location');
    }
    buffer.write('\nJelajahi destinasi ini di Viaja: ');
    buffer.write(AppShareLinks.destination(destination.id));
    return buffer.toString();
  }

  static String googleMapsDirectionsUrl({
    required double latitude,
    required double longitude,
  }) {
    return 'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude';
  }
}
