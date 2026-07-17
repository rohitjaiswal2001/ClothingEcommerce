/// Fake Store API prices are USD, so the whole app renders dollars.
String formatPrice(num value) => '\$${value.toStringAsFixed(2)}';
