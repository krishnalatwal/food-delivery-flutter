# Crave — Food Delivery (Flutter Starter)

A warm, clean food-delivery starter app for Krishna's GitHub portfolio.
Project 1 of 3 (2 Flutter + 1 Android native).

Built with **Flutter + Riverpod + Clean Architecture**, using **mock/local
data only** — no API keys, no Firebase, no Google Maps key needed to run it.

## Status

Working starter, verified on a Mac on 2026-12-21: `flutter analyze`
clean and 32/32 tests passing in a fresh clone. All data is mock/local
(see below) — no real orders, payments or accounts. Screenshots are
still to be added from a device run.

## Features

- **Home** — greeting + delivery address, search shortcut, category chips
  (Pizza / Burger / Biryani / …), top-rated restaurant list with offers.
  Tap the address at the top to switch between the saved addresses, and
  tap the bell for the Notifications screen.
- **Restaurant Detail** — hero photo, rating / time / delivery fee,
  menu grouped by category (Recommended / Mains / Sides / Breads /
  Desserts / Beverages) with veg-only filter, veg/non-veg markers,
  bestsellers, Add / + / − stepper, favourite (heart) toggle, restaurant
  info card (address, opening hours, cost for two), and customer reviews.
  An empty menu renders an explicit empty state, never a blank screen.
- **Search** — opening it lists every dish in the app; live search over
  restaurants by name or cuisine, plus a Dishes section: search dishes,
  add them to the cart, or tap one to open its restaurant
- **Cart** — one restaurant per order: adding from another restaurant asks
  first and, on confirm, clears the cart and starts fresh. Quantity
  steppers, bill breakdown with 5% GST, free-delivery progress (free
  above ₹499, otherwise ₹29), clear-cart button
- **Checkout (mock)** — address picker (3 saved addresses, shared with
  the address at the top of Home), UPI / Card / Cash on Delivery, promo
  codes (`CRAVE50` = 50% off up to ₹120, `WELCOME20` = 20% off up to
  ₹100) — the promo code is optional and leaving it blank is never an
  error — full bill (item total, GST, delivery, discount, to pay); no
  real payment is taken. The order carries the real restaurant name
  into tracking and order history.
- **Notifications (mock)** — order updates and offers with unread dots
  and a badge on the Home bell; tap one to mark it read, or mark all read
- **Live Order Tracking (mock)** — 4 progress steps (Confirmed →
  Preparing → Out for delivery → Delivered), a live OpenStreetMap with
  the rider moving from the restaurant to home, delivery-partner card
- **Profile** — working System / Light / Dark theme switcher, order
  history (all mock orders, newest first), favourites list, and settings
  rows that open info screens

## Design

Warm & appetising, Swiggy/Zomato-inspired but cleaner:

- **Primary:** `#E85D2A` warm orange-red · **Secondary:** `#FFB020` amber
  (ratings / highlights) · **Success:** `#1E9E6A`
- **Material 3**, light + dark themes, rounded cards (20 px radius),
  large food photos, generous spacing
- **Material You dynamic color** (`dynamic_color`): on Android 12+ the
  palette follows the wallpaper tones; everywhere else the brand seed
  above is used. See `AppTheme.lightWithDynamic` in `app_theme.dart`.
- **Adaptive navigation**: bottom bar on phones, a `NavigationRail` on
  tablets, foldables and wide windows (≥ 600 dp) — same four tabs,
  driven by one list in `app.dart`.
- **Micro-interactions**: the restaurant photo flies into the detail
  screen with a `Hero`, and the ADD stepper's quantity pops on change.
- Design tokens live in one place: `lib/core/theme/app_colors.dart`
  and `lib/core/theme/app_theme.dart` — change the palette there and
  the whole app follows. Reusable components:
  `lib/core/widgets/app_widgets.dart` (buttons, chips, section headers)
  and `lib/core/widgets/cards.dart` (restaurant + food-item cards).

## Tech stack

| Area | Choice |
| --- | --- |
| Language / UI | Dart, Flutter (Material 3) |
| State management | Riverpod 2 (`StateNotifierProvider`, `FutureProvider`) |
| Architecture | Clean-ish: `core/` (theme, widgets, utils) · `data/` (models, mock data, repository) · `features/` (one folder per screen) |
| Data | Mock data in `lib/data/mock_data.dart` (8 restaurants, 34 dishes, reviews) |
| Money | `intl` for ₹ formatting (`lib/core/utils/formatters.dart`); promo + GST helpers in `lib/core/utils/promo.dart` |
| Images | Public Unsplash URLs in mock data, with `errorBuilder` fallbacks so the app still looks fine offline |

## Folder structure

```
lib/
├── main.dart                  # ProviderScope entry point
├── app.dart                   # MaterialApp + bottom-nav shell
├── core/
│   ├── theme/
│   │   ├── app_colors.dart    # Palette + spacing tokens
│   │   └── app_theme.dart     # Light/dark ThemeData, ThemeModeNotifier
│   ├── utils/formatters.dart  # ₹ / minutes formatting
│   └── widgets/
│       ├── app_widgets.dart   # PrimaryButton, SectionHeader, AppChip
│       └── cards.dart         # RestaurantCard, FoodItemCard
├── data/
│   ├── models/models.dart     # Restaurant, MenuItem, CartItem, Order, Review
│   ├── mock_data.dart         # 8 restaurants + 34 menu items + reviews
│   └── repositories.dart      # RestaurantRepository (abstract) + mock impl
└── features/
    ├── home/home_screen.dart
    ├── restaurant/
    │   ├── restaurant_detail_screen.dart
    │   └── favourites_provider.dart
    ├── search/search_screen.dart
    ├── cart/
    │   ├── cart_actions.dart  # Add-to-cart flow incl. restaurant-switch confirm
    │   ├── cart_provider.dart # CartNotifier + lastOrderProvider + order history
    │   └── cart_screen.dart
    ├── checkout/checkout_screen.dart
    ├── notifications/notifications_screen.dart
    ├── tracking/
    │   ├── delivery_map.dart  # OpenStreetMap + rider marker
    │   └── tracking_screen.dart
    └── profile/
        ├── profile_screen.dart
        └── info_screen.dart
test/                           # 32 tests
├── cart_test.dart              # CartNotifier unit tests
├── cart_rules_test.dart        # Single-restaurant cart, search, address, notifications, optional promo
├── menu_test.dart              # Menu data + promo-code / GST tests
├── modern_ui_test.dart         # Dynamic colour, adaptive navigation, hero transition
├── app_semantics_test.dart     # Full app flow with semantics
├── detail_semantics_test.dart  # Restaurant detail with semantics
└── tracking_map_test.dart      # Delivery map / rider progress
```

The UI depends on `RestaurantRepository`, not on the mock — swap
`MockRestaurantRepository` for a real API/Firebase implementation in
`lib/data/repositories.dart` without touching any screen.

## How to run

Prerequisites: Flutter SDK 3.22+ (`flutter --version`), an emulator
or a physical device.

```bash
cd food-delivery-flutter
flutter pub get
flutter analyze        # optional, but recommended — currently: no issues found
flutter test           # 32 tests across the 7 files in test/
flutter run            # pick your emulator / device
```

Try this flow: Home → tap a restaurant → Add 2–3 dishes → View Cart →
Proceed to Checkout → Place Order → watch the Tracking screen.

## What still needs a real backend / API keys

Nothing is needed to run the starter. These are the next steps:

1. **Real backend** — replace `MockRestaurantRepository` with a REST /
   Firebase implementation; models are already plain Dart and testable.
2. **Live rider position** — Tracking now shows a real OpenStreetMap
   (`flutter_map`, no key needed), but the rider position is mock — a
   timer moves it along the route. A real backend would push the live
   position into `DeliveryMap.riderProgress`.
3. **Real payments** — Checkout is mock only. Add Razorpay / Stripe
   (test keys first) in `lib/features/checkout/checkout_screen.dart`.
4. **Auth** — add Firebase Auth / Supabase Auth; Profile is currently
   a static mock user.
5. **Images** — move from Unsplash URLs to your own CDN or
   `assets/images/` (see the commented `assets:` section in `pubspec.yaml`).
6. **Persistence** — cart currently lives in memory; add Hive / Drift /
   `shared_preferences` if you want it to survive restarts.

## Notes for reviewers

- This is a starter, not a production app: no real orders, payments,
  or accounts are created.
- Built for an intermediate/advanced developer — the interesting parts
  are the repository abstraction, the cart state machine, and the
  theme/design-token system, not just the screens.
```

