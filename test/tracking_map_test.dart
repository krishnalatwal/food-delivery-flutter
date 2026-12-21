import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_flutter/data/mock_data.dart';
import 'package:food_delivery_flutter/data/models/models.dart';
import 'package:food_delivery_flutter/features/tracking/tracking_screen.dart';

void main() {
  Order mockOrder({int statusIndex = 1}) => Order(
    id: 'CRV12345',
    restaurantName: 'Slice House',
    items: [CartItem(item: mockMenuItems[0])],
    total: 299,
    statusIndex: statusIndex,
    placedAt: DateTime.now(),
  );

  testWidgets('tracking shows a live map with the OSM credit', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: TrackingScreen(order: mockOrder())),
      ),
    );
    // pump(), not pumpAndSettle(): the rider timer keeps ticking.
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.textContaining('OpenStreetMap'), findsOneWidget);
    expect(find.textContaining('Arriving in'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Rahul • Your delivery partner'),
      200,
    );
    expect(find.text('Rahul • Your delivery partner'), findsOneWidget);
  });

  testWidgets('a delivered order shows the rider at home', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: TrackingScreen(order: mockOrder(statusIndex: 3)),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);
  });
}
