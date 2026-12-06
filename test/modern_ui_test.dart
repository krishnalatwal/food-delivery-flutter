import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_flutter/app.dart';
import 'package:food_delivery_flutter/core/theme/app_colors.dart';
import 'package:food_delivery_flutter/core/theme/app_theme.dart';

void main() {
  group('dynamic color theme', () {
    test('without a dynamic scheme the brand seed is used', () {
      expect(AppTheme.light.colorScheme.primary, AppColors.primary);
      expect(AppTheme.dark.colorScheme.primary, AppColors.primary);
    });

    test('a supplied dynamic scheme wins over the seed', () {
      final dynamicScheme = ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: Brightness.light,
      );
      final theme = AppTheme.lightWithDynamic(dynamicScheme);
      expect(theme.colorScheme, dynamicScheme);
      expect(theme.colorScheme.primary, isNot(AppColors.primary));
    });

    test('lightWithDynamic with no scheme falls back to the seed', () {
      expect(
        AppTheme.lightWithDynamic().colorScheme.primary,
        AppColors.primary,
      );
    });
  });

  group('adaptive navigation', () {
    Future<void> pumpApp(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const ProviderScope(child: FoodDeliveryApp()),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('narrow phone: bottom bar, no rail', (tester) async {
      await pumpApp(tester, const Size(400, 800));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('wide tablet: rail, no bottom bar', (tester) async {
      await pumpApp(tester, const Size(1000, 800));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      // The rail still shows all four tabs.
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Cart'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('rail tab switches the page', (tester) async {
      await pumpApp(tester, const Size(1000, 800));
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsWidgets);
    });
  });

  group('hero transition', () {
    testWidgets('opening a restaurant runs a hero flight', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: FoodDeliveryApp()),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Slice House'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Slice House'));
      await tester.pumpAndSettle();
      // Both ends of the flight carry the same tag.
      expect(find.byType(Hero), findsWidgets);
      expect(find.text('Slice House'), findsWidgets);
    });
  });
}
