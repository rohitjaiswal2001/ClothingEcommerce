import '../../products/models/product.dart';

/// A product (in an optional size) plus how many units of it sit in the bag.
/// Lines are identified by [key] — product id plus size — so the same
/// product in two sizes forms two independent lines.
class CartItem {
  const CartItem({required this.product, required this.quantity, this.size});

  final Product product;
  final int quantity;

  /// Selected size for apparel; `null` for products without sizes.
  final String? size;

  String get key => keyFor(product.id, size);

  double get lineTotal => product.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity, size: size);

  static String keyFor(int productId, String? size) =>
      size == null ? '$productId' : '$productId|$size';
}
