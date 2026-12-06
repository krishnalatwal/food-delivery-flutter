import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock_data.dart';
import '../../data/models/models.dart';
import 'cart_provider.dart';

/// The one place that adds a dish to the cart.
///
/// A cart holds items from a single restaurant (like Swiggy/Zomato). If
/// the cart already has items from another restaurant, the user is asked
/// first — confirming clears the cart and starts a fresh order from the
/// new restaurant. Both the detail screen and the search screen use this,
/// so the rule can never be bypassed from one of them.
Future<void> addToCart(
  BuildContext context,
  WidgetRef ref,
  MenuItem item,
) async {
  final notifier = ref.read(cartProvider.notifier);
  if (!notifier.conflictsWith(item)) {
    notifier.add(item);
    return;
  }

  final currentName =
      restaurantById(notifier.restaurantId!)?.name ?? 'another restaurant';
  final newName = restaurantById(item.restaurantId)?.name ?? 'a restaurant';
  final replace = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Start a fresh order?'),
      content: Text(
        'Your cart has items from $currentName. '
        'Adding from $newName will clear your cart.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep my cart'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Clear cart & add'),
        ),
      ],
    ),
  );
  if (replace == true) {
    notifier.replaceWith(item);
  }
}
