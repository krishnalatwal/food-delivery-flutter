import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_flutter/core/utils/promo.dart';
import 'package:food_delivery_flutter/data/mock_data.dart';

void main() {
  group('mock menu data', () {
    test('every restaurant has at least 3 menu items', () {
      for (final restaurant in mockRestaurants) {
        final items = menuFor(restaurant.id);
        expect(
          items.length,
          greaterThanOrEqualTo(3),
          reason: '${restaurant.name} has only ${items.length} items',
        );
      }
    });

    test('every menu item belongs to a known restaurant', () {
      final ids = mockRestaurants.map((r) => r.id).toSet();
      for (final item in mockMenuItems) {
        expect(ids, contains(item.restaurantId));
      }
    });

    test('menu items have a name, a price and an image', () {
      for (final item in mockMenuItems) {
        expect(item.name, isNotEmpty);
        expect(item.price, greaterThan(0));
        expect(item.imageUrl, startsWith('https://images.unsplash.com/'));
        expect(item.category, isNotEmpty);
      }
    });

    test('every restaurant has an address, hours and cost for two', () {
      for (final restaurant in mockRestaurants) {
        expect(restaurant.address, isNotEmpty);
        expect(restaurant.openingHours, isNotEmpty);
        expect(restaurant.costForTwo, greaterThan(0));
      }
    });

    test('menu item ids are unique', () {
      final ids = mockMenuItems.map((m) => m.id).toList();
      expect(ids.toSet().length, ids.length);
    });
  });

  group('promo codes', () {
    test('CRAVE50 gives 50% off, capped at 120', () {
      expect(promoDiscount('CRAVE50', 200), 100);
      expect(promoDiscount('CRAVE50', 400), 120);
      expect(promoDiscount('crave50', 200), 100);
    });

    test('WELCOME20 gives 20% off, capped at 100', () {
      expect(promoDiscount('WELCOME20', 400), 80);
      expect(promoDiscount('WELCOME20', 1000), 100);
    });

    test('unknown codes give no discount', () {
      expect(promoDiscount('NOPE', 500), 0);
      expect(promoDiscount('', 500), 0);
      expect(isValidPromo('CRAVE50'), isTrue);
      expect(isValidPromo('NOPE'), isFalse);
    });

    test('GST is 5% of the subtotal', () {
      expect(gstOn(500), 25);
      expect(gstOn(0), 0);
    });
  });
}
