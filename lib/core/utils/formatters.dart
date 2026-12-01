import 'package:intl/intl.dart';

final _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

/// Format a price as ₹249. Keep all money formatting in one place.
String formatPrice(double amount) => _inr.format(amount);

String formatMinutes(int minutes) => '$minutes min';
