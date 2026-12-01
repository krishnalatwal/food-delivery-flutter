/// Domain models — plain Dart, no Flutter imports, so they are easy
/// to unit-test and to swap for a real backend later.
library;

class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisines,
    required this.rating,
    required this.ratingCount,
    required this.deliveryTimeMinutes,
    required this.deliveryFee,
    required this.imageUrl,
    required this.isVeg,
    required this.address,
    required this.openingHours,
    required this.costForTwo,
    this.offer,
    this.distanceKm = 2.5,
  });

  final String id;
  final String name;
  final List<String> cuisines;
  final double rating;
  final int ratingCount;
  final int deliveryTimeMinutes;
  final double deliveryFee;
  final String imageUrl;
  final bool isVeg;
  final String address;
  final String openingHours;
  final double costForTwo;
  final String? offer;
  final double distanceKm;

  String get cuisineLabel => cuisines.join(' • ');
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.isVeg,
    this.category = 'Mains',
    this.rating = 4.5,
    this.isBestseller = false,
  });

  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isVeg;
  final String category;
  final double rating;
  final bool isBestseller;
}

/// A short mock review left by a customer for a restaurant.
class Review {
  const Review({
    required this.restaurantId,
    required this.reviewer,
    required this.rating,
    required this.text,
  });

  final String restaurantId;
  final String reviewer;
  final double rating;
  final String text;
}

class CartItem {
  const CartItem({required this.item, this.quantity = 1});

  final MenuItem item;
  final int quantity;

  double get total => item.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(item: item, quantity: quantity ?? this.quantity);
}

class Order {
  const Order({
    required this.id,
    required this.restaurantName,
    required this.items,
    required this.total,
    required this.statusIndex,
    required this.placedAt,
  });

  final String id;
  final String restaurantName;
  final List<CartItem> items;
  final double total;
  /// 0 = confirmed, 1 = preparing, 2 = on the way, 3 = delivered
  final int statusIndex;
  final DateTime placedAt;

  static const steps = [
    'Order confirmed',
    'Preparing your food',
    'Out for delivery',
    'Delivered',
  ];
}
