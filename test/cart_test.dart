import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_flutter/data/models/models.dart';
import 'package:food_delivery_flutter/features/cart/cart_provider.dart';

const _pizza = MenuItem(
  id: 'm1',
  restaurantId: 'r1',
  name: 'Margherita Pizza',
  description: 'Classic.',
  price: 249,
  imageUrl: '',
  isVeg: true,
);

void main() {
  test('adding the same item twice increments quantity, not the list', () {
    final cart = CartNotifier();
    cart.add(_pizza);
    cart.add(_pizza);
    expect(cart.state.length, 1);
    expect(cart.state.first.quantity, 2);
    expect(cart.subtotal, 498);
  });

  test('delivery is free at/above 499 and 29 below', () {
    final cart = CartNotifier();
    cart.add(_pizza); // 249
    expect(cart.deliveryFee, 29);
    cart.add(_pizza); // 498
    expect(cart.deliveryFee, 29);
    cart.add(_pizza); // 747
    expect(cart.deliveryFee, 0);
    expect(cart.total, 747);
  });

  test('removing the last unit removes the item', () {
    final cart = CartNotifier();
    cart.add(_pizza);
    cart.remove(_pizza);
    expect(cart.state, isEmpty);
  });
}
