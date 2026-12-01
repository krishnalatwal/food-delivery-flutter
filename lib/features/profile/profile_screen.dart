import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../cart/cart_provider.dart';

/// Profile: user card, theme switcher, mock orders, settings list.
/// The theme switcher actually works — it drives [themeModeProvider].
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final lastOrder = ref.watch(lastOrderProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(radius: 36, child: Icon(Icons.person, size: 40)),
          const SizedBox(height: 12),
          const Text(
            'Krishna',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const Text(
            'Food lover • Bengaluru',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const Text('Appearance', style: TextStyle(fontWeight: FontWeight.w700)),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
            ],
            selected: {themeMode},
            onSelectionChanged: (s) =>
                ref.read(themeModeProvider.notifier).set(s.first),
          ),
          const SizedBox(height: 20),
          const Text('Recent order', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: Text(
                lastOrder == null
                    ? 'No orders yet'
                    : 'Order ${lastOrder.id} • ${OrderStatusLabel(lastOrder.statusIndex)}',
              ),
              subtitle: Text(
                lastOrder == null
                    ? 'Place your first mock order from the Cart.'
                    : '${lastOrder.items.length} item(s)',
              ),
            ),
          ),
          const SizedBox(height: 20),
          ...[
            ('My addresses', Icons.location_on_outlined),
            ('Payment methods', Icons.payment_outlined),
            ('Notifications', Icons.notifications_outlined),
            ('Help & support', Icons.help_outline),
            ('About Crave', Icons.info_outline),
          ].map(
            (e) => Card(
              child: ListTile(
                leading: Icon(e.$2),
                title: Text(e.$1),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Crave v0.1.0 • Starter build • Mock data only',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

String OrderStatusLabel(int index) {
  const steps = ['Confirmed', 'Preparing', 'On the way', 'Delivered'];
  if (index < 0 || index >= steps.length) return 'Unknown';
  return steps[index];
}
