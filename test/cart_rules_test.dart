import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_flutter/data/mock_data.dart';
import 'package:food_delivery_flutter/data/repositories.dart';
import 'package:food_delivery_flutter/features/cart/cart_provider.dart';
import 'package:food_delivery_flutter/features/checkout/checkout_screen.dart';
import 'package:food_delivery_flutter/features/notifications/notifications_screen.dart';
import 'package:food_delivery_flutter/features/restaurant/favourites_provider.dart';

void main() {
  group('single-restaurant cart', () {
    test('items from the same restaurant add normally', () {
      final cart = CartNotifier();
      final first = mockMenuItems[0];
      final same = mockMenuItems.firstWhere(
        (m) => m.restaurantId == first.restaurantId && m.id != first.id,
      );
      cart.add(first);
      cart.add(same);
      expect(cart.totalItems, 2);
      expect(cart.restaurantId, first.restaurantId);
      expect(cart.conflictsWith(same), isFalse);
    });

    test('an item from another restaurant conflicts', () {
      final cart = CartNotifier();
      final first = mockMenuItems[0];
      final other = mockMenuItems.firstWhere(
        (m) => m.restaurantId != first.restaurantId,
      );
      cart.add(first);
      expect(cart.conflictsWith(other), isTrue);
      expect(cart.restaurantId, first.restaurantId);
    });

    test('replaceWith clears the cart and starts a fresh order', () {
      final cart = CartNotifier();
      final first = mockMenuItems[0];
      final other = mockMenuItems.firstWhere(
        (m) => m.restaurantId != first.restaurantId,
      );
      cart.add(first);
      cart.replaceWith(other);
      expect(cart.totalItems, 1);
      expect(cart.restaurantId, other.restaurantId);
    });

    test('an empty cart conflicts with nothing', () {
      final cart = CartNotifier();
      expect(cart.restaurantId, isNull);
      expect(cart.conflictsWith(mockMenuItems[0]), isFalse);
    });
  });

  group('search shows every dish', () {
    test('an empty dish search returns all dishes in the app', () async {
      final repo = MockRestaurantRepository();
      final dishes = await repo.searchDishes('');
      expect(dishes.length, mockMenuItems.length);
      expect(
        dishes.map((d) => d.id).toSet(),
        mockMenuItems.map((m) => m.id).toSet(),
      );
    });
  });

  group('delivery address', () {
    test('the default address is the first saved address', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(selectedAddressProvider), savedAddresses[0]);
    });
  });

  group('notifications', () {
    test('there are unread notifications until marked read', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(notificationsProvider.notifier);
      expect(notifier.unreadCount, greaterThan(0));
      notifier.markAllRead();
      expect(notifier.unreadCount, 0);
    });
  });

  group('promo code is optional', () {
    testWidgets('applying with an empty field shows no error',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          cartProvider.overrideWith(
            (ref) => CartNotifier()..add(mockMenuItems[0]),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: CheckoutScreen()),
        ),
      );
      await tester.pumpAndSettle();
      // Promo section is below the fold; drag the checkout list up.
      // (scrollUntilVisible is ambiguous here: nested scrollables.)
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('Promo code (optional)'), findsOneWidget);
      await tester.ensureVisible(find.text('Apply'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Invalid promo code'), findsNothing);
    });
  });
}
