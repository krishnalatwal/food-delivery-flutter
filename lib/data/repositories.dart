import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_data.dart';
import 'models/models.dart';

/// Repository abstraction — the UI depends on this, not on the mock.
/// Swap [MockRestaurantRepository] for a real API / Firebase
/// implementation later without touching any screen.
abstract class RestaurantRepository {
  Future<List<Restaurant>> getRestaurants();
  Future<List<MenuItem>> getMenu(String restaurantId);
  Future<List<Restaurant>> search(String query);
  Future<List<MenuItem>> searchDishes(String query);
}

class MockRestaurantRepository implements RestaurantRepository {
  @override
  Future<List<Restaurant>> getRestaurants() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return mockRestaurants;
  }

  @override
  Future<List<MenuItem>> getMenu(String restaurantId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return menuFor(restaurantId);
  }

  @override
  Future<List<Restaurant>> search(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return mockRestaurants;
    return mockRestaurants.where((r) {
      return r.name.toLowerCase().contains(q) ||
          r.cuisines.any((c) => c.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Future<List<MenuItem>> searchDishes(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final q = query.trim().toLowerCase();
    // Empty query shows every dish in the app, so opening Search
    // lists the food instead of an empty screen.
    if (q.isEmpty) return mockMenuItems;
    return mockMenuItems.where((m) {
      return m.name.toLowerCase().contains(q) ||
          m.description.toLowerCase().contains(q);
    }).toList();
  }
}

final restaurantRepositoryProvider = Provider<RestaurantRepository>(
  (ref) => MockRestaurantRepository(),
);

final restaurantsProvider = FutureProvider<List<Restaurant>>((ref) {
  return ref.watch(restaurantRepositoryProvider).getRestaurants();
});

final searchProvider = FutureProvider.family<List<Restaurant>, String>((
  ref,
  query,
) {
  return ref.watch(restaurantRepositoryProvider).search(query);
});

final dishSearchProvider = FutureProvider.family<List<MenuItem>, String>((
  ref,
  query,
) {
  return ref.watch(restaurantRepositoryProvider).searchDishes(query);
});
