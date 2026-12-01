import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_flutter/data/mock_data.dart';
import 'package:food_delivery_flutter/features/restaurant/restaurant_detail_screen.dart';

/// Reproduction test for the runtime assertion:
///   '!semantics.parentDataDirty': is not true
/// in package:flutter/src/rendering/object.dart
/// Exercises the restaurant detail screen with semantics enabled:
/// load the menu, scroll to it, toggle the veg-only switch, tap the
/// favourite heart, and scroll through menu + reviews.
void main() {
  testWidgets('detail screen with semantics: load, toggle veg, favourite, scroll',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: RestaurantDetailScreen(restaurant: mockRestaurants[0]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Menu items are lazily built by the sliver list: scroll down first.
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -500),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Margherita Pizza'), findsOneWidget);

    // Veg-only toggle (scroll it into view first).
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 500),
      1000,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    // Favourite heart in the app bar.
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    // Scroll through menu + reviews.
    for (var i = 0; i < 4; i++) {
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -600),
        1000,
      );
      await tester.pumpAndSettle();
    }
    expect(find.text('Reviews'), findsOneWidget);

    // Toggle veg back off.
    for (var i = 0; i < 4; i++) {
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 600),
        1000,
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    handle.dispose();
  });

  testWidgets('detail screen with semantics: thin-menu restaurant',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: RestaurantDetailScreen(restaurant: mockRestaurants[6]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -500),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Chocolate Sundae'), findsOneWidget);
    handle.dispose();
  });
}
