/// Promo-code logic, kept pure so it is easy to unit-test.
///
/// CRAVE50: 50% off, capped at ₹120.
/// WELCOME20: 20% off, capped at ₹100.
/// Anything else: no discount. Codes are case-insensitive, whitespace
/// is ignored.
double promoDiscount(String code, double subtotal) {
  switch (code.trim().toUpperCase()) {
    case 'CRAVE50':
      return (subtotal * 0.5).clamp(0, 120);
    case 'WELCOME20':
      return (subtotal * 0.2).clamp(0, 100);
    default:
      return 0;
  }
}

bool isValidPromo(String code) => promoDiscount(code, 1) > 0;

/// GST shown on the bill (display only — [CartNotifier.total] is
/// unchanged; the screens add GST to the amount shown as "To pay").
double gstOn(double subtotal) => subtotal * 0.05;
