import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';

/// Cart state — Riverpod [StateNotifier].
/// Kept as a list of [CartItem]s; quantity is merged per menu item.
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void add(MenuItem item) {
    final index = state.indexWhere((c) => c.item.id == item.id);
    if (index >= 0) {
      final updated = [...state];
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity + 1,
      );
      state = updated;
    } else {
      state = [...state, CartItem(item: item)];
    }
  }

  void remove(MenuItem item) {
    final index = state.indexWhere((c) => c.item.id == item.id);
    if (index < 0) return;
    final current = state[index];
    if (current.quantity <= 1) {
      state = [...state]..removeAt(index);
    } else {
      final updated = [...state];
      updated[index] = current.copyWith(quantity: current.quantity - 1);
      state = updated;
    }
  }

  /// The restaurant this cart belongs to, or null when the cart is empty.
  /// A cart holds items from one restaurant only — see [conflictsWith].
  String? get restaurantId =>
      state.isEmpty ? null : state.first.item.restaurantId;

  /// True when [item] is from a different restaurant than the cart.
  /// Adding it must clear the cart first (the UI asks before doing so).
  bool conflictsWith(MenuItem item) {
    final current = restaurantId;
    return current != null && current != item.restaurantId;
  }

  /// Clears the cart and adds [item] — the "start a fresh order" action,
  /// used after the user confirms replacing the cart.
  void replaceWith(MenuItem item) {
    state = [CartItem(item: item)];
  }

  int quantityOf(String menuItemId) {
    final found = state.where((c) => c.item.id == menuItemId);
    return found.isEmpty ? 0 : found.first.quantity;
  }

  double get subtotal => state.fold(0, (sum, c) => sum + c.total);
  int get totalItems => state.fold(0, (sum, c) => sum + c.quantity);

  /// Flat delivery fee for the mock checkout; free above ₹499.
  double get deliveryFee => subtotal >= 499 || subtotal == 0 ? 0 : 29;
  double get total => subtotal + deliveryFee;

  void clear() => state = [];
}

final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartItem>>(
      (ref) => CartNotifier(),
    );

/// The most recent (mock) order, shown on the Tracking screen.
final lastOrderProvider = StateProvider<Order?>((ref) => null);

/// Full order history, newest first. Checkout appends to it; the
/// Profile screen lists it.
final orderHistoryProvider = StateProvider<List<Order>>((ref) => []);
