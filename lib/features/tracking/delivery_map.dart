import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Live delivery map (OpenStreetMap — free, no API key, no billing).
///
/// Shows the restaurant, the rider and home, with the route line
/// between them. The rider marker moves as [riderProgress] goes from
/// 0 (at the restaurant) to 1 (at home); the Tracking screen drives it
/// with a timer.
class DeliveryMap extends StatelessWidget {
  const DeliveryMap({
    super.key,
    required this.restaurant,
    required this.home,
    required this.riderProgress,
  });

  final LatLng restaurant;
  final LatLng home;
  final double riderProgress;

  /// The route, as waypoints from the restaurant to home. A gentle
  /// curve instead of a straight line, so it reads as a road.
  List<LatLng> get _route => [
    restaurant,
    LatLng(
      restaurant.latitude - (restaurant.latitude - home.latitude) * 0.35,
      restaurant.longitude + (home.longitude - restaurant.longitude) * 0.45,
    ),
    LatLng(
      restaurant.latitude - (restaurant.latitude - home.latitude) * 0.7,
      restaurant.longitude + (home.longitude - restaurant.longitude) * 0.75,
    ),
    home,
  ];

  /// Straight-line distance between two points, in metres
  /// (equirectangular approximation — plenty for a short delivery route).
  double _segmentLength(LatLng a, LatLng b) {
    const earthRadius = 6371000.0;
    final dLat = (b.latitude - a.latitude) * math.pi / 180;
    final dLng = (b.longitude - a.longitude) * math.pi / 180;
    final lat = (a.latitude + b.latitude) / 2 * math.pi / 180;
    final x = dLng * math.cos(lat);
    return math.sqrt(x * x + dLat * dLat) * earthRadius;
  }

  /// The point [progress] (0..1) of the way along the route, walking
  /// the segments by their length so the rider moves at a steady speed.
  LatLng _pointAlong(List<LatLng> route, double progress) {
    final clamped = progress.clamp(0.0, 1.0);
    final lengths = <double>[];
    var total = 0.0;
    for (var i = 0; i < route.length - 1; i++) {
      final d = _segmentLength(route[i], route[i + 1]);
      lengths.add(d);
      total += d;
    }
    var remaining = clamped * total;
    for (var i = 0; i < lengths.length; i++) {
      if (remaining <= lengths[i]) {
        final t = lengths[i] == 0 ? 0.0 : remaining / lengths[i];
        return LatLng(
          route[i].latitude + (route[i + 1].latitude - route[i].latitude) * t,
          route[i].longitude +
              (route[i + 1].longitude - route[i].longitude) * t,
        );
      }
      remaining -= lengths[i];
    }
    return route.last;
  }

  @override
  Widget build(BuildContext context) {
    final route = _route;
    final rider = _pointAlong(route, riderProgress);
    final mid = LatLng(
      (restaurant.latitude + home.latitude) / 2,
      (restaurant.longitude + home.longitude) / 2,
    );
    return FlutterMap(
      options: MapOptions(initialCenter: mid, initialZoom: 14),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.food_delivery_flutter',
        ),
        PolylineLayer(
          polylines: [
            Polyline(
              points: route,
              color: Theme.of(context).colorScheme.primary,
              strokeWidth: 4,
            ),
          ],
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: restaurant,
              width: 40,
              height: 40,
              child: const Icon(
                Icons.restaurant,
                size: 32,
                color: Colors.orange,
              ),
            ),
            Marker(
              point: rider,
              width: 48,
              height: 48,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delivery_dining,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
            Marker(
              point: home,
              width: 40,
              height: 40,
              child: const Icon(Icons.home, size: 32, color: Colors.green),
            ),
          ],
        ),
      ],
    );
  }
}
