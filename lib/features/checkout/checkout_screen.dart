import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/promo.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/mock_data.dart';
import '../../data/models/models.dart';
import '../cart/cart_provider.dart';
import '../restaurant/favourites_provider.dart';
import '../tracking/tracking_screen.dart';

/// Checkout (mock): address + payment choice + promo code, no real
/// payment. On “Place order” it creates a mock [Order], appends it to
/// the order history, clears the cart and pushes the Tracking screen.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String _payment = 'UPI';
  final _promoController = TextEditingController();
  double _discount = 0;
  String? _promoError;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromo(double subtotal) {
    final code = _promoController.text;
    // Promo is optional: an empty field just means no discount, and
    // must never show an error.
    if (code.trim().isEmpty) {
      setState(() {
        _discount = 0;
        _promoError = null;
      });
      return;
    }
    final discount = promoDiscount(code, subtotal);
    setState(() {
      if (discount > 0) {
        _discount = discount;
        _promoError = null;
      } else {
        _discount = 0;
        _promoError = 'Invalid promo code';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(cartProvider.notifier);
    // The address is shared with Home — changing it at the top of the
    // home screen changes it here too.
    final address = ref.watch(selectedAddressProvider);
    final subtotal = notifier.subtotal;
    final gst = gstOn(subtotal);
    final delivery = notifier.deliveryFee;
    final toPay = subtotal + gst + delivery - _discount;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Deliver to', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          RadioGroup<String>(
            groupValue: address,
            onChanged: (v) => ref
                .read(selectedAddressProvider.notifier)
                .state = v!,
            child: Column(
              children: savedAddresses
                  .map(
                    (address) => Card(
                      child: RadioListTile<String>(
                        title: Text(address),
                        value: address,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Payment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          RadioGroup<String>(
            groupValue: _payment,
            onChanged: (v) => setState(() => _payment = v!),
            child: Column(
              children: ['UPI', 'Card', 'Cash on Delivery']
                  .map(
                    (method) => Card(
                      child: RadioListTile<String>(
                        title: Text(method),
                        subtitle: method == 'UPI'
                            ? const Text('Mock — no real payment is taken')
                            : null,
                        value: method,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Promo code (optional)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          // Promo code, stacked (not a Row): a Row with a button inside
          // a ListView sliver can be laid out with an unbounded width
          // during route transitions, which makes the button's
          // constraints infinite and throws a rendering assertion
          // ('BoxConstraints forces an infinite width', cascading into
          // '!semantics.parentDataDirty'). A Column is immune to that.
          TextField(
            controller: _promoController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'Optional — CRAVE50 or WELCOME20',
              errorText: _promoError,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              onPressed: () => _applyPromo(subtotal),
              child: const Text('Apply'),
            ),
          ),
          if (_discount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Promo applied — you save ${formatPrice(_discount)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          const SizedBox(height: 20),
          const Text('Bill details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _BillRow(label: 'Item total', value: formatPrice(subtotal)),
                  _BillRow(label: 'GST (5%)', value: formatPrice(gst)),
                  _BillRow(
                    label: 'Delivery fee',
                    value: delivery == 0 ? 'FREE' : formatPrice(delivery),
                  ),
                  if (_discount > 0)
                    _BillRow(
                      label: 'Promo discount',
                      value: '- ${formatPrice(_discount)}',
                    ),
                  const Divider(),
                  _BillRow(
                    label: 'To pay',
                    value: formatPrice(toPay),
                    bold: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Place Order • ${formatPrice(toPay)}',
            icon: Icons.check,
            onPressed: () {
              final items = ref.read(cartProvider);
              final restaurantId = notifier.restaurantId;
              final order = Order(
                id: 'CRV${DateTime.now().millisecondsSinceEpoch % 100000}',
                restaurantName: restaurantId == null
                    ? 'Your order'
                    : restaurantById(restaurantId)?.name ?? 'Your order',
                items: items,
                total: toPay,
                statusIndex: 1, // preparing
                placedAt: DateTime.now(),
              );
              ref.read(lastOrderProvider.notifier).state = order;
              ref.read(orderHistoryProvider.notifier).state = [
                order,
                ...ref.read(orderHistoryProvider),
              ];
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
