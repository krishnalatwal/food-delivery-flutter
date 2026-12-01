import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/mock_data.dart';
import '../cart/cart_provider.dart';
import '../restaurant/favourites_provider.dart';
import '../restaurant/restaurant_detail_screen.dart';
import 'info_screen.dart';

/// Profile: user card, theme switcher, order history, favourites,
/// and settings list. The theme switcher actually works — it drives
/// [themeModeProvider]. Every settings row opens a simple screen.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final orders = ref.watch(orderHistoryProvider);
    final favourites = ref.watch(favouriteRestaurantsProvider);
    final favouriteRestaurants = mockRestaurants
        .where((r) => favourites.contains(r.id))
        .toList();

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
          const Text('Order history', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (orders.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.receipt_long_outlined),
                title: Text('No orders yet'),
                subtitle: Text('Place your first mock order from the Cart.'),
              ),
            )
          else
            ...orders.map(
              (order) => Card(
                child: ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(
                    'Order ${order.id} • ${orderStatusLabel(order.statusIndex)}',
                  ),
                  subtitle: Text(
                    '${order.items.length} item(s) • ${order.placedAt.day}/${order.placedAt.month}/${order.placedAt.year}',
                  ),
                  trailing: Text('₹${order.total.toInt()}'),
                ),
              ),
            ),
          const SizedBox(height: 20),
          const Text('Favourites', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (favouriteRestaurants.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.favorite_border),
                title: Text('No favourites yet'),
                subtitle: Text(
                  'Tap the heart on a restaurant to save it here.',
                ),
              ),
            )
          else
            ...favouriteRestaurants.map(
              (r) => Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      r.imageUrl,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.restaurant),
                    ),
                  ),
                  title: Text(r.name),
                  subtitle: Text(r.cuisineLabel),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RestaurantDetailScreen(restaurant: r),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          ...[
            (
              'My addresses',
              Icons.location_on_outlined,
              const InfoScreen(
                title: 'My addresses',
                lines: savedAddresses,
              ),
            ),
            (
              'Payment methods',
              Icons.payment_outlined,
              const InfoScreen(
                title: 'Payment methods',
                lines: [
                  'UPI • krishna@okhdfcbank',
                  'Card • Visa •• 4242',
                  'Cash on Delivery',
                ],
              ),
            ),
            (
              'Notifications',
              Icons.notifications_outlined,
              const InfoScreen(
                title: 'Notifications',
                lines: [
                  'Order updates — on',
                  'Offers and discounts — on',
                  'New restaurants near you — off',
                ],
              ),
            ),
            (
              'Help & support',
              Icons.help_outline,
              const InfoScreen(
                title: 'Help & support',
                lines: [
                  'This is a mock app — no real orders are placed.',
                  'For a real issue, contact support@crave.example.',
                ],
              ),
            ),
            (
              'About Crave',
              Icons.info_outline,
              const InfoScreen(
                title: 'About Crave',
                lines: [
                  'Crave v0.1.0 • Starter build • Mock data only',
                  'Flutter + Riverpod + Material 3',
                ],
              ),
            ),
          ].map(
            (e) => Card(
              child: ListTile(
                leading: Icon(e.$2),
                title: Text(e.$1),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => e.$3),
                ),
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

String orderStatusLabel(int index) {
  const steps = ['Confirmed', 'Preparing', 'On the way', 'Delivered'];
  if (index < 0 || index >= steps.length) return 'Unknown';
  return steps[index];
}
