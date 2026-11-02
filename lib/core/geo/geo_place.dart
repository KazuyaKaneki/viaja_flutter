import 'package:latlong2/latlong.dart';

/// A free-text place found through the server's `/api/geo/search`
/// (OpenStreetMap data via Photon).
class GeoPlace {
  final String name;
  final String subtitle;
  final LatLng latLng;
  final String type;

  const GeoPlace({
    required this.name,
    this.subtitle = '',
    required this.latLng,
    this.type = 'place',
  });

  /// Name with its area, e.g. "Tembalang, Semarang, Jawa Tengah".
  String get fullName => subtitle.isEmpty ? name : '$name, $subtitle';

  static GeoPlace? tryParse(Object? json) {
    if (json is! Map) return null;
    final name = json['name'];
    final lat = json['latitude'];
    final lng = json['longitude'];
    if (name is! String || name.isEmpty || lat is! num || lng is! num) {
      return null;
    }
    return GeoPlace(
      name: name,
      subtitle: json['subtitle'] is String ? json['subtitle'] as String : '',
      latLng: LatLng(lat.toDouble(), lng.toDouble()),
      type: json['type'] is String ? json['type'] as String : 'place',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'subtitle': subtitle,
    'latitude': latLng.latitude,
    'longitude': latLng.longitude,
    'type': type,
  };

  @override
  bool operator ==(Object other) =>
      other is GeoPlace &&
      other.name == name &&
      other.subtitle == subtitle &&
      other.latLng == latLng &&
      other.type == type;

  @override
  int get hashCode => Object.hash(name, subtitle, latLng, type);
}
