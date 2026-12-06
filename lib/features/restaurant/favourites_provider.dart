import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Favourited restaurant ids. The heart toggle on the detail screen
/// and the Favourites section on the Profile screen share this.
final favouriteRestaurantsProvider =
    StateProvider<Set<String>>((ref) => <String>{});

/// Three saved delivery addresses used by Checkout.
const savedAddresses = [
  'Home • 12, 80 Feet Road, Koramangala, Bengaluru 560095',
  'Work • 45, 100 Feet Road, Indiranagar, Bengaluru 560038',
  'Other • 22, 27th Main, HSR Layout, Bengaluru 560102',
];

/// The delivery address shown on Home and used by Checkout.
/// Tapping the address on Home changes it (see home_screen.dart).
final selectedAddressProvider =
    StateProvider<String>((ref) => savedAddresses[0]);
