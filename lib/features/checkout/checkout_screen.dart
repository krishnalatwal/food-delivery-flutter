import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/models.dart';
import '../cart/cart_provider.dart';
import '../tracking/tracking_screen.dart';

/// Checkout (mock): address + payment choice, no real payment.
/// On “Place order” it creates a mock [Order], clears the cart and
/// pushes the Tracking screen.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String _payment = 'UPI';
  String _address = 'Koramangala, Bengaluru 560095';

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(cartProvider.notifier);
    final total = notifier.total;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Deliver to', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(_address),
              subtitle: const Text('Home • Default'),
              trailing: TextButton(
                onPressed: () {
                  setState(() => _address = 'HSR Layout, Bengaluru 560102');
                },
                child: const Text('Change'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Payment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...['UPI', 'Card', 'Cash on Delivery'].map(
            (method) => Card(
              child: RadioListTile<String>(
                title: Text(method),
                subtitle: method == 'UPI'
                    ? const Text('Mock — no real payment is taken')
                    : null,
                value: method,
                groupValue: _payment,
                onChanged: (v) => setState(() => _payment = v!),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('To pay', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text(formatPrice(total), style: const TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Place Order • ${formatPrice(total)}',
            icon: Icons.check,
            onPressed: () {
              final items = ref.read(cartProvider);
              final order = Order(
                id: 'CRV${DateTime.now().millisecondsSinceEpoch % 100000}',
                restaurantName: 'Your order',
                items: items,
                total: total,
                statusIndex: 1, // preparing
                placedAt: DateTime.now(),
              );
              ref.read(lastOrderProvider.notifier).state = order;
              notifier.clear();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => TrackingScreen(order: order),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          const Text(
            'Demo checkout — no money is charged and no order is sent to a restaurant.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
