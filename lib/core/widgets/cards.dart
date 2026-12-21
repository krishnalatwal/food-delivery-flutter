import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../features/restaurant/restaurant_detail_screen.dart';

/// Large restaurant card used on Home / Search.
/// Big photo on top, name + rating + meta below, offer chip if present.
/// All images use an [errorBuilder] so the app still looks fine offline.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    super.key,
    required this.restaurant,
    this.heroContext = 'list',
  });

  final Restaurant restaurant;

  /// Distinguishes the same restaurant appearing in multiple kept-alive
  /// tabs (Home + Search in an IndexedStack): Hero tags must be unique
  /// within a route subtree, so each tab passes its own context.
  final String heroContext;

  String get _heroTag => 'restaurant-image-$heroContext-${restaurant.id}';

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap:
            () => Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => RestaurantDetailScreen(
                      restaurant: restaurant,
                      heroTag: _heroTag,
                    ),
              ),
            ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                // Hero: the photo flies into the detail screen's app bar
                // image (same tag there), so the tap feels continuous.
                Hero(
                  tag: _heroTag,
                  child: Image.network(
                    restaurant.imageUrl,
                    height: 170,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, _, _) => Container(
                          height: 170,
                          color: AppColors.primarySoft,
                          child: const Icon(Icons.restaurant, size: 48),
                        ),
                  ),
                ),
                if (restaurant.offer != null)
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        restaurant.offer!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      _RatingPill(restaurant: restaurant),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    restaurant.cuisineLabel,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 16),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          formatMinutes(restaurant.deliveryTimeMinutes),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.location_on_outlined, size: 16),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${restaurant.distanceKm} km',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          restaurant.deliveryFee == 0
                              ? 'Free delivery'
                              : '₹${restaurant.deliveryFee.toInt()} delivery',
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingPill extends StatelessWidget {
  const _RatingPill({required this.restaurant});
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accentGreen,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            restaurant.rating.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 2),
          const Icon(Icons.star, size: 13, color: Colors.white),
        ],
      ),
    );
  }
}

/// Menu item row used on the Restaurant Detail screen.
class FoodItemCard extends StatelessWidget {
  const FoodItemCard({
    super.key,
    required this.item,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  final MenuItem item;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 12,
                        color:
                            item.isVeg
                                ? AppColors.accentGreen
                                : AppColors.accentRed,
                      ),
                      const SizedBox(width: 6),
                      if (item.isBestseller)
                        const Text(
                          'Bestseller',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatPrice(item.price),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Fixed width: the ADD button must never be laid out with
            // an infinite width (that triggered a rendering assertion
            // when this card sat inside a sliver group).
            SizedBox(
              width: 104,
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item.imageUrl,
                      width: 96,
                      height: 84,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (_, _, _) => Container(
                            width: 96,
                            height: 84,
                            color: AppColors.primarySoft,
                            child: const Icon(Icons.fastfood),
                          ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  quantity == 0
                      ? OutlinedButton(
                        onPressed: onAdd,
                        child: const Text('ADD'),
                      )
                      : Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.primary),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 18),
                              onPressed: onRemove,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 28,
                                minHeight: 28,
                              ),
                              style: IconButton.styleFrom(
                                minimumSize: const Size(28, 28),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                            // The number pops on every change, so the
                            // stepper feels alive instead of just swapping.
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              transitionBuilder:
                                  (child, animation) => ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  ),
                              child: Text(
                                '$quantity',
                                key: ValueKey(quantity),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 18),
                              onPressed: onAdd,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 28,
                                minHeight: 28,
                              ),
                              style: IconButton.styleFrom(
                                minimumSize: const Size(28, 28),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
