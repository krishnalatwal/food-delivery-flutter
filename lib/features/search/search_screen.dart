import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/cards.dart';
import '../../data/mock_data.dart';
import '../../data/repositories.dart';
import '../cart/cart_actions.dart';
import '../cart/cart_provider.dart';
import '../restaurant/restaurant_detail_screen.dart';

/// Search: live search over mock restaurants and dishes.
/// Dishes can be added to the cart from here, or tapping one opens
/// its restaurant.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(searchProvider(_query));
    final dishesAsync = ref.watch(dishSearchProvider(_query));
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              autofocus: false,
              decoration: const InputDecoration(
                hintText: 'Pizza, biryani, dosa…',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: resultsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Search failed: $e')),
                data: (restaurants) {
                  return dishesAsync.when(
                    loading:
                        () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Search failed: $e')),
                    data: (dishes) {
                      if (restaurants.isEmpty && dishes.isEmpty) {
                        return const Center(
                          child: Text(
                            'No restaurants or dishes found.\nTry “pizza” or “biryani”.',
                            textAlign: TextAlign.center,
                          ),
                        );
                      }
                      return ListView(
                        children: [
                          if (restaurants.isNotEmpty) ...[
                            const Text(
                              'Restaurants',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...restaurants.map(
                              (r) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: RestaurantCard(
                                  restaurant: r,
                                  heroContext: 'search',
                                ),
                              ),
                            ),
                          ],
                          if (dishes.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            const Text(
                              'Dishes',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...dishes.map((dish) {
                              final restaurant = restaurantById(
                                dish.restaurantId,
                              );
                              final quantity = ref
                                  .watch(cartProvider)
                                  .where((c) => c.item.id == dish.id)
                                  .fold(0, (sum, c) => sum + c.quantity);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Card(
                                  child: ListTile(
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        dish.imageUrl,
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (_, _, _) =>
                                                const Icon(Icons.fastfood),
                                      ),
                                    ),
                                    title: Text(dish.name),
                                    subtitle: Text(
                                      '${restaurant?.name ?? ''} • ${formatPrice(dish.price)}',
                                    ),
                                    trailing:
                                        quantity == 0
                                            ? OutlinedButton(
                                              onPressed:
                                                  () => addToCart(
                                                    context,
                                                    ref,
                                                    dish,
                                                  ),
                                              child: const Text('ADD'),
                                            )
                                            : Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.remove,
                                                  ),
                                                  onPressed:
                                                      () => ref
                                                          .read(
                                                            cartProvider
                                                                .notifier,
                                                          )
                                                          .remove(dish),
                                                ),
                                                Text('$quantity'),
                                                IconButton(
                                                  icon: const Icon(Icons.add),
                                                  onPressed:
                                                      () => addToCart(
                                                        context,
                                                        ref,
                                                        dish,
                                                      ),
                                                ),
                                              ],
                                            ),
                                    onTap:
                                        restaurant == null
                                            ? null
                                            : () => Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder:
                                                    (_) =>
                                                        RestaurantDetailScreen(
                                                          restaurant:
                                                              restaurant,
                                                        ),
                                              ),
                                            ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
