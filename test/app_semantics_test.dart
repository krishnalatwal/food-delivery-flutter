import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_flutter/app.dart';

/// Full-app flow with semantics enabled, to hunt for:
///   '!semantics.parentDataDirty': is not true
/// in package:flutter/src/rendering/object.dart
/// Flow: home -> category chip -> restaurant -> add to cart -> view cart
/// -> checkout (promo + payment + place order) -> tracking -> profile.
void main() {
  testWidgets('full app flow with semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const ProviderScope(child: FoodDeliveryApp()),
    );
    await tester.pumpAndSettle();

    // Home: tap a category chip.
    await tester.tap(find.text('Pizza'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pizza'));
    await tester.pumpAndSettle();

    // Open the first restaurant.
    await tester.ensureVisible(find.text('Slice House'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Slice House'));
    await tester.pumpAndSettle();

    // Scroll to the menu and add a dish.
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -500),
      1000,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ADD').first);
    await tester.pumpAndSettle();

    // View cart from the bottom button.
    await tester.tap(find.textContaining('View Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your Cart'), findsOneWidget);

    // Proceed to checkout.
    await tester.tap(find.textContaining('Proceed to Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Checkout'), findsOneWidget);

    // Promo code (fling the checkout list down first: the promo field
    // is lazily built and does not exist until scrolled into view).
    for (var i = 0; i < 3; i++) {
      await tester.fling(
        find.byType(ListView),
        const Offset(0, -400),
        1000,
      );
      await tester.pumpAndSettle();
    }
    await tester.enterText(
      find.byType(TextField).first,
      'CRAVE50',
    );
    await tester.pumpAndSettle();

    // Place order -> tracking.
    await tester.tap(find.textContaining('Place Order'));
    await tester.pumpAndSettle();
    expect(find.text('Order confirmed'), findsOneWidget);

    // Back to home (tracking replaced checkout, so the stack is
    // Home -> Detail -> Cart -> Tracking): pop three times.
    for (var i = 0; i < 3; i++) {
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);

    // Theme switcher.
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    handle.dispose();
  });
}
