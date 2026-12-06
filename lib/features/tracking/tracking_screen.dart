import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import 'delivery_map.dart';

/// Live Order Tracking: progress steps + a live OpenStreetMap with the
/// rider moving from the restaurant to home. No API key or billing is
/// needed (OpenStreetMap tiles); the coordinates and the rider position
/// are mock for now — a real backend would send the live position.
class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key, required this.order});

  final Order order;

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  // Mock Koramangala coordinates for the restaurant and the home address.
  static const _restaurant = LatLng(12.9352, 77.6245);
  static const _home = LatLng(12.9279, 77.6271);

  /// 0 = at the restaurant, 1 = at home.
  late double _progress;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // The rider starts at the restaurant and moves toward home as the
    // order progresses; a delivered order sits at home.
    _progress = switch (widget.order.statusIndex) {
      0 => 0.0,
      1 => 0.05,
      2 => 0.5,
      _ => 1.0,
    };
    if (_progress < 1.0) {
      _timer = Timer.periodic(const Duration(seconds: 2), (_) {
        if (!mounted) return;
        setState(() {
          _progress = (_progress + 0.1).clamp(0.0, 1.0);
        });
        if (_progress >= 1.0) _timer?.cancel();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Live map ---
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 220,
              child: DeliveryMap(
                restaurant: _restaurant,
                home: _home,
                riderProgress: _progress,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Map data © OpenStreetMap contributors',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 20),
          Text(
            'Arriving in ~${25 - order.statusIndex * 5} min',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            'Total ${formatPrice(order.total)} • ${order.items.length} item(s)',
          ),
          const SizedBox(height: 20),
          ...Order.steps.asMap().entries.map((entry) {
            final i = entry.key;
            final done = i <= order.statusIndex;
            final current = i == order.statusIndex;
            return ListTile(
              leading: Icon(
                done ? Icons.check_circle : Icons.circle_outlined,
                color: done ? AppColors.accentGreen : null,
              ),
              title: Text(
                entry.value,
                style: TextStyle(
                  fontWeight: current ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
              subtitle: current ? const Text('In progress') : null,
            );
          }),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: const Text('Rahul • Your delivery partner'),
              subtitle: const Text('Call or message — mock contact'),
              trailing: IconButton(
                icon: const Icon(Icons.call),
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}
