import 'models/models.dart';

/// Mock data only — no network calls, no API keys.
///
/// Images are Unsplash URLs (stable, public). Replace with your own
/// CDN / assets when you add a real backend. If offline, Flutter shows
/// the grey placeholder in [NetworkImageWithFallback] behaviour via
/// `errorBuilder` in the cards.

String _img(String id) =>
    'https://images.unsplash.com/$id?auto=format&fit=crop&w=800&q=80';

const _categories = [
  'Pizza',
  'Burger',
  'North Indian',
  'South Indian',
  'Chinese',
  'Desserts',
  'Healthy',
  'Biryani',
];

List<String> get categories => List.unmodifiable(_categories);

final List<Restaurant> mockRestaurants = [
  Restaurant(
    id: 'r1',
    name: 'Slice House',
    cuisines: ['Pizza', 'Italian'],
    rating: 4.6,
    ratingCount: 1284,
    deliveryTimeMinutes: 30,
    deliveryFee: 29,
    imageUrl: _img('photo-1513104890138-7c749659a591'),
    isVeg: false,
    offer: '50% OFF up to ₹120',
  ),
  Restaurant(
    id: 'r2',
    name: 'Burger Theory',
    cuisines: ['Burgers', 'American'],
    rating: 4.4,
    ratingCount: 932,
    deliveryTimeMinutes: 25,
    deliveryFee: 0,
    imageUrl: _img('photo-1568901346375-23c9450c58cd'),
    isVeg: false,
    offer: 'Free delivery',
  ),
  Restaurant(
    id: 'r3',
    name: 'Biryani Blues',
    cuisines: ['Biryani', 'North Indian'],
    rating: 4.7,
    ratingCount: 2410,
    deliveryTimeMinutes: 35,
    deliveryFee: 19,
    imageUrl: _img('photo-1563379091339-03b21ab4a4f8'),
    isVeg: false,
    offer: 'Buy 1 Get 1',
  ),
  Restaurant(
    id: 'r4',
    name: 'Green Bowl Co.',
    cuisines: ['Healthy', 'Salads'],
    rating: 4.5,
    ratingCount: 640,
    deliveryTimeMinutes: 20,
    deliveryFee: 0,
    imageUrl: _img('photo-1512621776951-a57141f2eefd'),
    isVeg: true,
    offer: '20% OFF',
  ),
  Restaurant(
    id: 'r5',
    name: 'Dragon Wok',
    cuisines: ['Chinese', 'Asian'],
    rating: 4.3,
    ratingCount: 1105,
    deliveryTimeMinutes: 28,
    deliveryFee: 25,
    imageUrl: _img('photo-1525755662778-989d0524087e'),
    isVeg: false,
  ),
  Restaurant(
    id: 'r6',
    name: 'Dosa Junction',
    cuisines: ['South Indian'],
    rating: 4.6,
    ratingCount: 1870,
    deliveryTimeMinutes: 22,
    deliveryFee: 0,
    imageUrl: _img('photo-1630383249896-424e482df921'),
    isVeg: true,
    offer: 'Free delivery',
  ),
  Restaurant(
    id: 'r7',
    name: 'Sweet Tooth',
    cuisines: ['Desserts', 'Ice Cream'],
    rating: 4.8,
    ratingCount: 754,
    deliveryTimeMinutes: 18,
    deliveryFee: 15,
    imageUrl: _img('photo-1563805042-7684c019e1cb'),
    isVeg: true,
  ),
  Restaurant(
    id: 'r8',
    name: 'Tandoori Nights',
    cuisines: ['North Indian', 'Tandoor'],
    rating: 4.5,
    ratingCount: 1530,
    deliveryTimeMinutes: 32,
    deliveryFee: 29,
    imageUrl: _img('photo-1585937421612-70a008356fbe'),
    isVeg: false,
    offer: 'Flat ₹100 OFF',
  ),
];

final List<MenuItem> mockMenuItems = [
  // Slice House
  MenuItem(
    id: 'm1',
    restaurantId: 'r1',
    name: 'Margherita Pizza',
    description: 'Classic tomato, fresh mozzarella and basil.',
    price: 249,
    imageUrl: _img('photo-1574071318508-1cdbab80d002'),
    isVeg: true,
    isBestseller: true,
  ),
  MenuItem(
    id: 'm2',
    restaurantId: 'r1',
    name: 'Pepperoni Feast',
    description: 'Double pepperoni, mozzarella, oregano.',
    price: 349,
    imageUrl: _img('photo-1628840042765-356cda07504e'),
    isVeg: false,
    rating: 4.7,
  ),
  MenuItem(
    id: 'm3',
    restaurantId: 'r1',
    name: 'Garlic Bread Supreme',
    description: 'Cheesy garlic bread with herbs.',
    price: 149,
    imageUrl: _img('photo-1573140247632-f8fd74997d5c'),
    isVeg: true,
  ),
  // Burger Theory
  MenuItem(
    id: 'm4',
    restaurantId: 'r2',
    name: 'Smash Burger',
    description: 'Double smashed patty, cheddar, house sauce.',
    price: 299,
    imageUrl: _img('photo-1553979459-d2229ba7433b'),
    isVeg: false,
    isBestseller: true,
  ),
  MenuItem(
    id: 'm5',
    restaurantId: 'r2',
    name: 'Paneer Crunch Burger',
    description: 'Crispy paneer, mint mayo, pickled onion.',
    price: 229,
    imageUrl: _img('photo-1606755962773-d324e0a13086'),
    isVeg: true,
  ),
  MenuItem(
    id: 'm6',
    restaurantId: 'r2',
    name: 'Peri Peri Fries',
    description: 'Fries tossed in peri peri seasoning.',
    price: 119,
    imageUrl: _img('photo-1573080496219-bb080dd4f877'),
    isVeg: true,
  ),
  // Biryani Blues
  MenuItem(
    id: 'm7',
    restaurantId: 'r3',
    name: 'Hyderabadi Chicken Biryani',
    description: 'Aged basmati, saffron, fried onion, raita.',
    price: 329,
    imageUrl: _img('photo-1589302168068-964664d93dc0'),
    isVeg: false,
    isBestseller: true,
    rating: 4.8,
  ),
  MenuItem(
    id: 'm8',
    restaurantId: 'r3',
    name: 'Veg Dum Biryani',
    description: 'Slow-cooked vegetables, saffron, mint.',
    price: 259,
    imageUrl: _img('photo-1596797038530-2c107229654b'),
    isVeg: true,
  ),
  // Green Bowl
  MenuItem(
    id: 'm9',
    restaurantId: 'r4',
    name: 'Buddha Bowl',
    description: 'Quinoa, chickpea, avocado, tahini.',
    price: 279,
    imageUrl: _img('photo-1546069901-ba9599a7e63c'),
    isVeg: true,
    isBestseller: true,
  ),
  // Dragon Wok
  MenuItem(
    id: 'm10',
    restaurantId: 'r5',
    name: 'Hakka Noodles',
    description: 'Stir-fried noodles, peppers, spring onion.',
    price: 219,
    imageUrl: _img('photo-1585032226651-759b368d7246'),
    isVeg: true,
  ),
  MenuItem(
    id: 'm11',
    restaurantId: 'r5',
    name: 'Chilli Chicken',
    description: 'Indo-Chinese chilli chicken, peppers.',
    price: 299,
    imageUrl: _img('photo-1569058242253-92a9c755a0ec'),
    isVeg: false,
  ),
  // Dosa Junction
  MenuItem(
    id: 'm12',
    restaurantId: 'r6',
    name: 'Masala Dosa',
    description: 'Crisp dosa, potato masala, chutney, sambar.',
    price: 129,
    imageUrl: _img('photo-1668236543090-82eba5ee5976'),
    isVeg: true,
    isBestseller: true,
  ),
  // Sweet Tooth
  MenuItem(
    id: 'm13',
    restaurantId: 'r7',
    name: 'Chocolate Sundae',
    description: 'Vanilla ice cream, hot fudge, nuts.',
    price: 199,
    imageUrl: _img('photo-1563805042-7684c019e1cb'),
    isVeg: true,
  ),
  // Tandoori Nights
  MenuItem(
    id: 'm14',
    restaurantId: 'r8',
    name: 'Butter Chicken',
    description: 'Tandoori chicken in creamy tomato gravy.',
    price: 349,
    imageUrl: _img('photo-1603894584373-5ac82b2ae398'),
    isVeg: false,
    isBestseller: true,
    rating: 4.7,
  ),
  MenuItem(
    id: 'm15',
    restaurantId: 'r8',
    name: 'Paneer Tikka',
    description: 'Char-grilled paneer, peppers, mint chutney.',
    price: 289,
    imageUrl: _img('photo-1567188040759-fb8a883dc6d6'),
    isVeg: true,
  ),
];

List<MenuItem> menuFor(String restaurantId) =>
    mockMenuItems.where((m) => m.restaurantId == restaurantId).toList();
