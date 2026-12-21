import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/cards.dart';
import '../../data/mock_data.dart';
import '../../data/models/models.dart';
import '../../data/repositories.dart';
import '../cart/cart_actions.dart';
import '../cart/cart_provider.dart';
import '../cart/cart_screen.dart';
import 'favourites_provider.dart';

/// Restaurant detail: hero image, meta, info card, reviews, and the
/// menu grouped by category, with Add / +/-. Adding here updates the
/// shared cart (see [cartProvider]).
///
/// A thin menu can never look blank: an empty menu (or an empty
/// veg-only filter) renders an explicit empty state.
///
/// NOTE: the menu slivers are built flat into the [CustomScrollView].
/// An earlier version wrapped them in a [SliverMainAxisGroup]; that
/// triggered rendering assertions (infinite-width layout of the ADD
/// button, and '!semantics.parentDataDirty' on device) when the menu
/// loaded or the veg filter changed, so the group is deliberately
/// not used here.
class RestaurantDetailScreen extends ConsumerStatefulWidget {
  const RestaurantDetailScreen({
    super.key,
    required this.restaurant,
    this.heroTag,
  });

  final Restaurant restaurant;

  /// Hero tag matching the tapped card (unique per tab); falls back to a
  /// per-restaurant tag when opened without a card.
  final String? heroTag;

  @override
  ConsumerState<RestaurantDetailScreen> createState() =>
      _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState
    extends ConsumerState<RestaurantDetailScreen> {
  bool _vegOnly = false;

  static const _categoryOrder = [
    'Recommended',
    'Mains',
    'Sides',
    'Breads',
    'Desserts',
    'Beverages',
  ];

  @override
  Widget build(BuildContext context) {
    final restaurant = widget.restaurant;
    final menuAsync = ref.watch(_menuProvider(restaurant.id));
    final cart = ref.watch(cartProvider);
    final favourites = ref.watch(favouriteRestaurantsProvider);
    final isFavourite = favourites.contains(restaurant.id);

    final List<Widget> menuSlivers = menuAsync.when(
      loading:
          () => const [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
      error:
          (e, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Could not load menu: $e'),
              ),
            ),
          ],
      data: (menu) {
        final visible = _vegOnly ? menu.where((m) => m.isVeg).toList() : menu;
        if (visible.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const Icon(Icons.restaurant_menu_outlined, size: 64),
                    const SizedBox(height: 12),
                    Text(
                      menu.isEmpty
                          ? 'No dishes listed yet'
                          : 'No veg dishes here',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      menu.isEmpty
                          ? 'This restaurant has not added its menu yet. Check back soon.'
                          : 'Try turning off the veg-only filter.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ];
        }
        final grouped = <String, List<MenuItem>>{};
        for (final item in visible) {
          grouped.putIfAbsent(item.category, () => []).add(item);
        }
        final orderedCategories = [
          ..._categoryOrder.where(grouped.containsKey),
          ...grouped.keys.where((c) => !_categoryOrder.contains(c)),
        ];
        final slivers = <Widget>[];
        for (final category in orderedCategories) {
          slivers.add(
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  category,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          );
          slivers.add(
            SliverList(
              delegate: SliverChildBuilderDelegate((context, i) {
                final item = grouped[category]![i];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: FoodItemCard(
                    item: item,
                    quantity: ref
                        .read(cartProvider.notifier)
                        .quantityOf(item.id),
                    // Goes through the shared helper: if the cart holds
                    // another restaurant's items, the user is asked first.
                    onAdd: () => addToCart(context, ref, item),
                    onRemove:
                        () => ref.read(cartProvider.notifier).remove(item),
                  ),
                );
              }, childCount: grouped[category]!.length),
            ),
          );
        }
        // Reviews, after the menu.
        final reviews = reviewsFor(restaurant.id);
        if (reviews.isNotEmpty) {
          slivers.add(
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Reviews',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
          );
          slivers.add(
            SliverList(
              delegate: SliverChildBuilderDelegate((context, i) {
                final review = reviews[i];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text(review.reviewer[0])),
                      title: Text('${review.reviewer} • ★ ${review.rating}'),
                      subtitle: Text(review.text),
                    ),
                  ),
                );
              }, childCount: reviews.length),
            ),
          );
        }
        slivers.add(const SliverToBoxAdapter(child: SizedBox(height: 16)));
        return slivers;
      },
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            actions: [
              IconButton(
                icon: Icon(
                  isFavourite ? Icons.favorite : Icons.favorite_border,
                  color: isFavourite ? AppColors.accentRed : Colors.white,
                ),
                onPressed: () {
                  final notifier = ref.read(
                    favouriteRestaurantsProvider.notifier,
                  );
                  final updated = {...favourites};
                  if (isFavourite) {
                    updated.remove(restaurant.id);
                  } else {
                    updated.add(restaurant.id);
                  }
                  notifier.state = updated;
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              // Same Hero tag as the card on Home/Search: the photo flies
              // here from the list when the restaurant opens.
              background: Hero(
                tag: widget.heroTag ?? 'restaurant-image-${restaurant.id}',
                child: Image.network(
                  restaurant.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, _, _) => Container(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        child: const Icon(Icons.restaurant, size: 64),
                      ),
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.name,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      if (restaurant.isVeg)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.accentGreen),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Pure Veg',
                            style: TextStyle(
                              color: AppColors.accentGreen,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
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
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '🎉 ${restaurant.offer}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _InfoRow(
                            icon: Icons.location_on_outlined,
                            text: restaurant.address,
                          ),
                          const SizedBox(height: 8),
                          _InfoRow(
                            icon: Icons.access_time_outlined,
                            text: 'Open ${restaurant.openingHours}',
                          ),
                          const SizedBox(height: 8),
                          _InfoRow(
                            icon: Icons.wallet_outlined,
                            text:
                                'Cost for two: ${formatPrice(restaurant.costForTwo)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text(
                        'Menu',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      const Text('Veg only'),
                      Switch(
                        value: _vegOnly,
                        onChanged: (v) => setState(() => _vegOnly = v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          ...menuSlivers,
        ],
      ),
      bottomNavigationBar:
          cart.isEmpty
              ? null
              : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    onPressed:
                        () => Navigator.of(context).push(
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }
}

final _menuProvider = FutureProvider.family<List<MenuItem>, String>((
  ref,
  restaurantId,
) {
  return ref.watch(restaurantRepositoryProvider).getMenu(restaurantId);
});
