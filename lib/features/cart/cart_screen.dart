import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/promo.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/mock_data.dart';
import 'cart_provider.dart';
import '../checkout/checkout_screen.dart';

/// Cart: quantity steppers, bill breakdown, free-delivery progress.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final notifier = ref.read(cartProvider.notifier);

    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Your Cart')),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_bag_outlined, size: 64),
              SizedBox(height: 12),
              Text('Your cart is empty', style: TextStyle(fontSize: 18)),
              SizedBox(height: 4),
              Text('Add something delicious from a restaurant.'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        actions: [
          TextButton(
            onPressed: () => notifier.clear(),
            child: const Text('Clear cart'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // The cart holds one restaurant's items only, so say which.
          if (notifier.restaurantId != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'From ${restaurantById(notifier.restaurantId!)?.name ?? 'a restaurant'}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ...cart.map(
            (c) => Card(
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    c.item.imageUrl,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 56,
                      height: 56,
                      color: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      child: const Icon(Icons.fastfood),
                    ),
                  ),
                ),
                title: Text(c.item.name),
                subtitle: Text(formatPrice(c.item.price)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () => notifier.remove(c.item),
                    ),
                    Text('${c.quantity}'),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => notifier.add(c.item),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (notifier.deliveryFee > 0)
            Text(
              'Add ${formatPrice(499 - notifier.subtotal)} more for free delivery',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          const SizedBox(height: 16),
          const Text('Bill details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          _BillRow(label: 'Item total', value: formatPrice(notifier.subtotal)),
          _BillRow(
            label: 'GST (5%)',
            value: formatPrice(gstOn(notifier.subtotal)),
          ),
          _BillRow(
            label: 'Delivery fee',
            value: notifier.deliveryFee == 0
                ? 'FREE'
                : formatPrice(notifier.deliveryFee),
          ),
          const Divider(),
          _BillRow(
            label: 'To pay',
            value: formatPrice(
              notifier.total + gstOn(notifier.subtotal),
            ),
            bold: true,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label:
                'Proceed to Checkout • ${formatPrice(notifier.total + gstOn(notifier.subtotal))}',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CheckoutScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({required this.label, required this.value, this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
