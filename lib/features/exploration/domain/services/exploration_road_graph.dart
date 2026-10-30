import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/core/config/sample_data.dart';

/// How the user travels to the destination; picks the routing profile.
enum RouteProfile {
  walking('Jalan kaki', 'routed-foot', 'foot'),
  driving('Kendaraan', 'routed-car', 'driving');

  final String label;
  final String server;
  final String profile;

  const RouteProfile(this.label, this.server, this.profile);
}

class ExplorationRoadNode {
  final String id;
  final double latitude;
  final double longitude;
  final String streetName;

  const ExplorationRoadNode({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.streetName,
  });
}

class ExplorationRoadEdge {
  final String fromNodeId;
  final String toNodeId;
  final double distanceMeters;

  const ExplorationRoadEdge({
    required this.fromNodeId,
    required this.toNodeId,
    required this.distanceMeters,
  });
}

class ExplorationRouteStep {
  final IconData icon;
  final String instruction;

  const ExplorationRouteStep({required this.icon, required this.instruction});
}

class ExplorationRoadGraph {
  ExplorationRoadGraph._() {
    _initGraph();
  }

  static final ExplorationRoadGraph instance = ExplorationRoadGraph._();

  final Map<String, ExplorationRoadNode> _nodes = {};
  final Map<String, List<String>> _adjacencyList = {};
  final List<ExplorationRoadEdge> _edges = [];

  Map<String, ExplorationRoadNode> get nodes => Map.unmodifiable(_nodes);
  List<ExplorationRoadEdge> get edges => List.unmodifiable(_edges);

  void _addNode(String id, double lat, double lon, String streetName) {
    _nodes[id] = ExplorationRoadNode(
      id: id,
      latitude: lat,
      longitude: lon,
      streetName: streetName,
    );
    _adjacencyList[id] = [];
  }

  void _addEdge(String fromId, String toId) {
    final from = _nodes[fromId];
    final to = _nodes[toId];
    if (from == null || to == null) return;

    final distance = _calculateDistance(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );

    _edges.add(
      ExplorationRoadEdge(
        fromNodeId: fromId,
        toNodeId: toId,
        distanceMeters: distance,
      ),
    );

    _adjacencyList[fromId]?.add(toId);
    _adjacencyList[toId]?.add(fromId);
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371000.0;
    final phi1 = lat1 * math.pi / 180.0;
    final phi2 = lat2 * math.pi / 180.0;
    final deltaPhi = (lat2 - lat1) * math.pi / 180.0;
    final deltaLambda = (lon2 - lon1) * math.pi / 180.0;

    final a =
        math.sin(deltaPhi / 2) * math.sin(deltaPhi / 2) +
        math.cos(phi1) *
            math.cos(phi2) *
            math.sin(deltaLambda / 2) *
            math.sin(deltaLambda / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return r * c;
  }

  void _initGraph() {
    _addNode('user-start', -7.609500, 110.206500, 'Jl. Medang Kamulan');
    _addNode('node-manohara-gate', -7.609650, 110.207280, 'Jl. Medang Kamulan');
    _addNode(
      'node-east-park-south',
      -7.608300,
      110.207220,
      'Jl. Medang Kamulan',
    );
    _addNode(
      'node-east-park-north',
      -7.606350,
      110.206750,
      'Jl. Medang Kamulan',
    );
    _addNode('node-kenari-junction', -7.604850, 110.206350, 'Jl. Badrawati');

    _addNode('node-kenari-west', -7.604850, 110.204500, 'Jl. Badrawati');
    _addNode(
      'node-badrawati-northwest',
      -7.606200,
      110.204000,
      'Jl. Badrawati',
    );
    _addNode('badrawati-gate', -7.607874, 110.204000, 'Jl. Badrawati');
    _addNode('candi-borobudur', -7.607874, 110.203751, 'Candi Borobudur');

    _addNode(
      'node-balaputradewa-west',
      -7.606000,
      110.209000,
      'Jl. Balaputradewa',
    );
    _addNode('balaputradewa-mid', -7.606200, 110.212500, 'Jl. Balaputradewa');
    _addNode(
      'balaputradewa-syailendra-junc',
      -7.604600,
      110.215500,
      'Jl. Syailendra Raya',
    );
    _addNode(
      'syailendra-brojonalan-junc',
      -7.604000,
      110.217500,
      'Jl. Brojonalan',
    );
    _addNode('brojonalan-pawon', -7.603600, 110.218500, 'Jl. Brojonalan');
    _addNode('candi-pawon', -7.603400, 110.219600, 'Candi Pawon');

    _addNode(
      'mendut-road-west',
      -7.603800,
      110.224000,
      'Jl. Raya Borobudur–Mendut',
    );
    _addNode(
      'mendut-road-mid',
      -7.604200,
      110.230000,
      'Jl. Raya Borobudur–Mendut',
    );
    _addNode('mendut-junc', -7.604400, 110.235000, 'Jl. Mayor Kusen');
    _addNode('candi-mendut', -7.604500, 110.237800, 'Candi Mendut');

    _addNode('candirejo-branch', -7.608000, 110.220000, 'Jl. Candirejo');
    _addNode('candirejo-mid', -7.612000, 110.225000, 'Jl. Candirejo');
    _addNode('candirejo-approach', -7.616000, 110.230000, 'Jl. Candirejo');
    _addNode(
      'desa-wisata-candirejo',
      -7.618000,
      110.233300,
      'Desa Wisata Candirejo',
    );

    _addNode(
      'node-north-corridor-1',
      -7.601500,
      110.204500,
      'Jl. Balaputradewa Utara',
    );
    _addNode(
      'node-north-corridor-2',
      -7.595500,
      110.203200,
      'Jl. Borobudur–Ngadiharjo',
    );
    _addNode('svargabumi-road-2', -7.593000, 110.203000, 'Jl. Ngaran Lor');
    _addNode(
      'svargabumi-borobudur',
      -7.591000,
      110.202500,
      'Svargabumi Borobudur',
    );

    _addNode('dagi-junc', -7.594500, 110.201500, 'Jl. Dagi');
    _addNode('dagi-ascent', -7.591000, 110.200800, 'Jl. Puncak Dagi');
    _addNode('bukit-dagi', -7.588000, 110.199800, 'Bukit Dagi');

    _addNode('node-badrawati-south', -7.611100, 110.206900, 'Jl. Badrawati');
    _addNode(
      'node-badrawati-southwest',
      -7.611500,
      110.201500,
      'Jl. Badrawati',
    );
    _addNode('karangrejo-east', -7.609200, 110.198000, 'Jl. Karangrejo');
    _addNode('karangrejo-mid', -7.608500, 110.190000, 'Jl. Karangrejo');
    _addNode('karangrejo-west', -7.607800, 110.182000, 'Jl. Karangrejo Barat');
    _addNode('setumbu-junc', -7.607000, 110.176000, 'Jl. Punthuk Setumbu');
    _addNode('punthuk-setumbu', -7.606200, 110.172200, 'Punthuk Setumbu');

    _addNode('rhema-approach', -7.606500, 110.169000, 'Jl. Bukit Rhema');
    _addNode('bukit-rhema', -7.606000, 110.165800, 'Bukit Rhema (Gereja Ayam)');

    _addEdge('user-start', 'node-manohara-gate');
    _addEdge('node-manohara-gate', 'node-east-park-south');
    _addEdge('node-east-park-south', 'node-east-park-north');
    _addEdge('node-east-park-north', 'node-kenari-junction');

    _addEdge('node-kenari-junction', 'node-kenari-west');
    _addEdge('node-kenari-west', 'node-badrawati-northwest');
    _addEdge('node-badrawati-northwest', 'badrawati-gate');
    _addEdge('badrawati-gate', 'candi-borobudur');

    _addEdge('node-east-park-north', 'node-balaputradewa-west');
    _addEdge('node-kenari-junction', 'node-balaputradewa-west');
    _addEdge('node-balaputradewa-west', 'balaputradewa-mid');
    _addEdge('balaputradewa-mid', 'balaputradewa-syailendra-junc');
    _addEdge('balaputradewa-syailendra-junc', 'syailendra-brojonalan-junc');
    _addEdge('syailendra-brojonalan-junc', 'brojonalan-pawon');
    _addEdge('brojonalan-pawon', 'candi-pawon');

    _addEdge('syailendra-brojonalan-junc', 'mendut-road-west');
    _addEdge('mendut-road-west', 'mendut-road-mid');
    _addEdge('mendut-road-mid', 'mendut-junc');
    _addEdge('mendut-junc', 'candi-mendut');

    _addEdge('syailendra-brojonalan-junc', 'candirejo-branch');
    _addEdge('candirejo-branch', 'candirejo-mid');
    _addEdge('candirejo-mid', 'candirejo-approach');
    _addEdge('candirejo-approach', 'desa-wisata-candirejo');

    _addEdge('node-kenari-junction', 'node-north-corridor-1');
    _addEdge('node-north-corridor-1', 'node-north-corridor-2');
    _addEdge('node-north-corridor-2', 'svargabumi-road-2');
    _addEdge('svargabumi-road-2', 'svargabumi-borobudur');

    _addEdge('node-north-corridor-2', 'dagi-junc');
    _addEdge('dagi-junc', 'dagi-ascent');
    _addEdge('dagi-ascent', 'bukit-dagi');

    _addEdge('node-manohara-gate', 'node-badrawati-south');
    _addEdge('node-badrawati-south', 'node-badrawati-southwest');
    _addEdge('node-badrawati-southwest', 'karangrejo-east');
    _addEdge('karangrejo-east', 'karangrejo-mid');
    _addEdge('karangrejo-mid', 'karangrejo-west');
    _addEdge('karangrejo-west', 'setumbu-junc');
    _addEdge('setumbu-junc', 'punthuk-setumbu');

    _addEdge('setumbu-junc', 'rhema-approach');
    _addEdge('rhema-approach', 'bukit-rhema');
  }

  static const String userStartId = 'user-start';
  static const String userStartStreet = 'Jl. Medang Kamulan';
  static const String userPositionLabel = 'Lokasimu';
  static const double localGraphRadiusMeters = 300;
  static const Duration osrmTimeout = Duration(seconds: 5);

  /// Default origin: the demo start node next to Borobudur.
  static const LatLng demoOrigin = LatLng(-7.609500, 110.206500);

  /// True when [origin] is close enough to the demo start node to reuse the
  /// hand-made road graph around Borobudur.
  bool isNearLocalGraph(LatLng origin) {
    final start = _nodes[userStartId];
    if (start == null) return false;
    return HaversineDistanceCalculator.calculateDistanceMeters(
          origin.latitude,
          origin.longitude,
          start.latitude,
          start.longitude,
        ) <=
        localGraphRadiusMeters;
  }

  /// Offline path: the local graph near Borobudur (sample builds only),
  /// otherwise a straight line from [origin] to the destination.
  List<ExplorationRoadNode> localPath(
    ExplorationDestination destination, {
    LatLng origin = demoOrigin,
  }) {
    final useLocalGraph = SampleData.enabled && isNearLocalGraph(origin);
    if (useLocalGraph) {
      final path = findPathBfs(userStartId, destination.id);
      if (path.isNotEmpty) return path;
    }
    return [
      ExplorationRoadNode(
        id: userStartId,
        latitude: origin.latitude,
        longitude: origin.longitude,
        streetName: useLocalGraph ? userStartStreet : userPositionLabel,
      ),
      ExplorationRoadNode(
        id: destination.id,
        latitude: destination.latitude,
        longitude: destination.longitude,
        streetName: destination.name,
      ),
    ];
  }

  Future<List<ExplorationRoadNode>> fetchOsrmOrBfsPath(
    ExplorationDestination destination, {
    LatLng origin = demoOrigin,
    http.Client? client,
    RouteProfile profile = RouteProfile.walking,
  }) async {
    final fallback = localPath(destination, origin: origin);
    if (client == null &&
        !kIsWeb &&
        Platform.environment.containsKey('FLUTTER_TEST')) {
      return fallback;
    }

    final httpClient = client ?? http.Client();
    try {
      final uri = Uri.parse(
        'https://routing.openstreetmap.de/${profile.server}/route/v1/${profile.profile}/${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}?overview=full&geometries=geojson&steps=true',
      );
      final response = await httpClient.get(uri).timeout(osrmTimeout);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final routes = json['routes'] as List<dynamic>?;
        if (routes != null && routes.isNotEmpty) {
          final firstRoute = routes[0] as Map<String, dynamic>;
          final geometry = firstRoute['geometry'] as Map<String, dynamic>?;
          final coordinates = geometry?['coordinates'] as List<dynamic>?;
          if (coordinates != null && coordinates.length >= 2) {
            final osrmNodes = <ExplorationRoadNode>[];
            for (int i = 0; i < coordinates.length; i++) {
              final pair = coordinates[i] as List<dynamic>;
              final lon = (pair[0] as num).toDouble();
              final lat = (pair[1] as num).toDouble();
              final isFirst = i == 0;
              final isLast = i == coordinates.length - 1;
              osrmNodes.add(
                ExplorationRoadNode(
                  id: isFirst
                      ? userStartId
                      : (isLast ? destination.id : 'osrm-node-$i'),
                  latitude: lat,
                  longitude: lon,
                  streetName: isFirst
                      ? fallback.first.streetName
                      : (isLast ? destination.name : 'Koridor Rute'),
                ),
              );
            }
            return osrmNodes;
          }
        }
      }
    } catch (_) {
      // Offline or OSRM unavailable: use the local path below.
    } finally {
      if (client == null) httpClient.close();
    }

    return fallback;
  }

  List<ExplorationRoadNode> findPathBfs(
    String startNodeId,
    String targetDestinationId,
  ) {
    if (!_nodes.containsKey(startNodeId) ||
        !_nodes.containsKey(targetDestinationId)) {
      return const [];
    }
    if (startNodeId == targetDestinationId) {
      return [_nodes[startNodeId]!];
    }

    final queue = Queue<String>();
    final visited = <String>{startNodeId};
    final parentMap = <String, String?>{startNodeId: null};

    queue.add(startNodeId);
    bool found = false;

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (current == targetDestinationId) {
        found = true;
        break;
      }

      final neighbors = _adjacencyList[current] ?? const [];
      for (final neighbor in neighbors) {
        if (!visited.contains(neighbor)) {
          visited.add(neighbor);
          parentMap[neighbor] = current;
          queue.add(neighbor);
        }
      }
    }

    if (!found) return const [];

    final path = <ExplorationRoadNode>[];
    String? curr = targetDestinationId;
    while (curr != null) {
      path.add(_nodes[curr]!);
      curr = parentMap[curr];
    }
    return path.reversed.toList();
  }

  List<ExplorationRoadNode> findPathDfs(
    String startNodeId,
    String targetDestinationId,
  ) {
    if (!_nodes.containsKey(startNodeId) ||
        !_nodes.containsKey(targetDestinationId)) {
      return const [];
    }
    if (startNodeId == targetDestinationId) {
      return [_nodes[startNodeId]!];
    }

    final visited = <String>{};
    final path = <ExplorationRoadNode>[];

    bool dfs(String currentId) {
      visited.add(currentId);
      path.add(_nodes[currentId]!);

      if (currentId == targetDestinationId) {
        return true;
      }

      final neighbors = _adjacencyList[currentId] ?? const [];
      for (final neighbor in neighbors) {
        if (!visited.contains(neighbor)) {
          if (dfs(neighbor)) {
            return true;
          }
        }
      }

      path.removeLast();
      return false;
    }

    dfs(startNodeId);
    return path;
  }

  double calculatePathDistance(List<ExplorationRoadNode> path) {
    if (path.length <= 1) return 0.0;
    double total = 0.0;
    for (int i = 0; i < path.length - 1; i++) {
      total += _calculateDistance(
        path[i].latitude,
        path[i].longitude,
        path[i + 1].latitude,
        path[i + 1].longitude,
      );
    }
    return total;
  }

  List<ExplorationRouteStep> buildRouteSteps(
    List<ExplorationRoadNode> path,
    String destinationId,
  ) {
    if (destinationId == 'candi-borobudur') {
      return const [
        ExplorationRouteStep(
          icon: Icons.arrow_upward_rounded,
          instruction: 'Lurus 200 m di Jl. Badrawati',
        ),
        ExplorationRouteStep(
          icon: Icons.turn_right_rounded,
          instruction: 'Belok kanan menuju gerbang utama',
        ),
      ];
    }

    if (destinationId == 'candi-pawon') {
      return const [
        ExplorationRouteStep(
          icon: Icons.arrow_upward_rounded,
          instruction: 'Telusuri Jl. Balaputradewa',
        ),
        ExplorationRouteStep(
          icon: Icons.turn_right_rounded,
          instruction: 'Belok menuju Jl. Brojonalan ke Candi Pawon',
        ),
      ];
    }

    if (path.length <= 1) {
      return const [
        ExplorationRouteStep(
          icon: Icons.arrow_upward_rounded,
          instruction: 'Lurus menuju destinasi',
        ),
      ];
    }

    final targetName = path.last.streetName;
    final distinctRoads = <String>[];
    for (final node in path) {
      if (!distinctRoads.contains(node.streetName) &&
          node.streetName != path.first.streetName &&
          node.streetName != path.last.streetName) {
        distinctRoads.add(node.streetName);
      }
    }

    final firstRoad = distinctRoads.isNotEmpty
        ? distinctRoads.first
        : path[1].streetName;
    final approachRoad = distinctRoads.length > 1
        ? distinctRoads.last
        : firstRoad;

    return [
      ExplorationRouteStep(
        icon: Icons.arrow_upward_rounded,
        instruction: 'Telusuri $firstRoad',
      ),
      ExplorationRouteStep(
        icon: Icons.turn_right_rounded,
        instruction: 'Belok menuju $approachRoad ke $targetName',
      ),
    ];
  }
}
