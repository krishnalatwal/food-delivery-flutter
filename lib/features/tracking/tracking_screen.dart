import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';

/// Live Order Tracking (mock): progress steps + a map placeholder.
/// No Google Maps key is needed — the map area is a stylised placeholder
/// with a route line and rider pin. Swap it for `google_maps_flutter`
/// later (see README “What still needs a real backend”).
class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Map placeholder ---
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                const SizedBox.expand(
                  child: CustomPaint(painter: _RoutePainter()),
                ),
                const Positioned(
                  left: 24,
                  top: 24,
                  child: Icon(Icons.restaurant, size: 32, color: AppColors.primary),
                ),
                const Positioned(
                  right: 32,
                  bottom: 32,
                  child: Icon(Icons.home, size: 32, color: AppColors.primary),
                ),
                Positioned(
                  left: 120,
                  top: 90,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delivery_dining,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Positioned(
                  left: 16,
                  bottom: 12,
                  child: Text(
                    'Map placeholder — add google_maps_flutter + API key later',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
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

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(40, 40)
      ..quadraticBezierTo(size.width * 0.5, size.height * 0.2, size.width * 0.6, size.height * 0.55)
      ..quadraticBezierTo(size.width * 0.7, size.height * 0.8, size.width - 48, size.height - 48);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
