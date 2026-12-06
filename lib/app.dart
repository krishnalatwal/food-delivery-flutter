import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/cart/cart_screen.dart';
import 'features/home/home_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/search/search_screen.dart';

/// Root widget + adaptive navigation shell.
///
/// The shell holds Home / Search / Cart / Profile in an [IndexedStack],
/// and detail / checkout / tracking screens are pushed on top with
/// [Navigator.push]. No router package is needed yet.
///
/// The theme is Material You: on Android 12+ [DynamicColorBuilder]
/// hands the wallpaper tones to [AppTheme], so the palette follows the
/// device; everywhere else the brand seed is used.
class FoodDeliveryApp extends ConsumerWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        return MaterialApp(
          title: 'Crave — Food Delivery',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightWithDynamic(lightDynamic),
          darkTheme: AppTheme.darkWithDynamic(darkDynamic),
          // Follows the device setting; the Profile screen lets the user
          // override it (see [ThemeModeNotifier] in app_theme.dart).
          themeMode: ref.watch(themeModeProvider),
          home: const MainShell(),
        );
      },
    );
  }
}

final _selectedTabProvider = StateProvider<int>((ref) => 0);

/// One source of truth for the four tabs: (icon, selected icon, label).
/// The same list drives the bottom bar on phones and the rail on wide
/// screens, so the two can never drift apart.
typedef _Tab = (IconData icon, IconData selectedIcon, String label);

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static const _pages = <Widget>[
    HomeScreen(),
    SearchScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  static const _tabs = <_Tab>[
    (Icons.home_outlined, Icons.home, 'Home'),
    (Icons.search_outlined, Icons.search, 'Search'),
    (Icons.shopping_bag_outlined, Icons.shopping_bag, 'Cart'),
    (Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(_selectedTabProvider);
    void select(int i) =>
        ref.read(_selectedTabProvider.notifier).state = i;

    // Canonical M3 breakpoints: compact phones keep the bottom bar;
    // medium screens (tablets, foldables, desktop windows) get a rail
    // on the left instead, so the content gets the full width.
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selected,
              onDestinationSelected: select,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final tab in _tabs)
                  NavigationRailDestination(
                    icon: Icon(tab.$1),
                    selectedIcon: Icon(tab.$2),
                    label: Text(tab.$3),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: IndexedStack(index: selected, children: _pages),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(index: selected, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: select,
        destinations: [
          for (final tab in _tabs)
            NavigationDestination(
              icon: Icon(tab.$1),
              selectedIcon: Icon(tab.$2),
              label: tab.$3,
            ),
        ],
      ),
    );
  }
}
