import 'dart:collection';
import 'dart:convert';
import 'dart:io';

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

  void _initGraph() {}

  static const String userStartId = 'user-start';
  static const String userStartStreet = 'Lokasimu';
  static const String userPositionLabel = 'Lokasimu';
  static const double localGraphRadiusMeters = 300;
  static const Duration osrmTimeout = Duration(seconds: 5);

  /// Default origin: neutral center coordinate when no GPS fix is available.
  static const LatLng demoOrigin = LatLng(-2.548926, 118.014863);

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
      total += HaversineDistanceCalculator.calculateDistanceMeters(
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
