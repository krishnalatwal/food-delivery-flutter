import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/cards.dart';
import '../../data/models/models.dart';
import '../../data/repositories.dart';
import '../cart/cart_provider.dart';
import '../cart/cart_screen.dart';

/// Restaurant detail: hero image, meta, menu list with Add / +/-.
/// Adding here updates the shared cart (see [cartProvider]).
class RestaurantDetailScreen extends ConsumerWidget {
  const RestaurantDetailScreen({super.key, required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuAsync = ref.watch(
      _menuProvider(restaurant.id),
    );
    final cart = ref.watch(cartProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                restaurant.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: const Icon(Icons.restaurant, size: 64),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(restaurant.cuisineLabel),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text('★ ${restaurant.rating}'),
                      const SizedBox(width: 12),
                      Text(formatMinutes(restaurant.deliveryTimeMinutes)),
                      const SizedBox(width: 12),
                      Text(
                        restaurant.deliveryFee == 0
                            ? 'Free delivery'
                            : '₹${restaurant.deliveryFee.toInt()} delivery',
                      ),
                    ],
                  ),
                  if (restaurant.offer != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '🎉 ${restaurant.offer}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text('Menu', style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            ),
          ),
          menuAsync.when(
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Could not load menu: $e'),
              ),
            ),
            data: (menu) => SliverList(
              delegate: SliverChildBuilderDelegate((context, i) {
                final item = menu[i];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: FoodItemCard(
                    item: item,
                    quantity: ref
                        .read(cartProvider.notifier)
                        .quantityOf(item.id),
                    onAdd: () =>
                        ref.read(cartProvider.notifier).add(item),
                    onRemove: () =>
                        ref.read(cartProvider.notifier).remove(item),
                  ),
                );
              }, childCount: menu.length),
            ),
          ),
        ],
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  ),
                  child: Text(
                    'View Cart • ${formatPrice(ref.read(cartProvider.notifier).total)}',
                  ),
                ),
              ),
            ),
    );
  }
}

final _menuProvider = FutureProvider.family<List<MenuItem>, String>((
  ref,
  restaurantId,
) {
  return ref.watch(restaurantRepositoryProvider).getMenu(restaurantId);
});
