import 'package:flutter/foundation.dart';

import '../../products/models/product.dart';
import '../models/cart_item.dart';

/// In-memory only — the cart lives exactly as long as the app session, per
/// the brief. Lines are keyed by product id + size (see [CartItem.keyFor]).
class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = <String, CartItem>{};

  List<CartItem> get items => List<CartItem>.unmodifiable(_items.values);
  bool get isEmpty => _items.isEmpty;

  int get totalQuantity =>
      _items.values.fold(0, (int sum, CartItem item) => sum + item.quantity);

  double get subtotal =>
      _items.values.fold(0, (double sum, CartItem item) => sum + item.lineTotal);

  int quantityOf(int productId, {String? size}) =>
      _items[CartItem.keyFor(productId, size)]?.quantity ?? 0;

  void add(Product product, {String? size}) {
    final String key = CartItem.keyFor(product.id, size);
    final CartItem? existing = _items[key];
    _items[key] = existing == null
        ? CartItem(product: product, quantity: 1, size: size)
        : existing.copyWith(quantity: existing.quantity + 1);
    notifyListeners();
  }

  void increment(String key) {
    final CartItem? item = _items[key];
    if (item == null) return;
    _items[key] = item.copyWith(quantity: item.quantity + 1);
    notifyListeners();
  }

  /// Decrementing the last unit removes the line entirely.
  void decrement(String key) {
    final CartItem? item = _items[key];
    if (item == null) return;
    if (item.quantity <= 1) {
      _items.remove(key);
    } else {
      _items[key] = item.copyWith(quantity: item.quantity - 1);
    }
    notifyListeners();
  }

  void remove(String key) {
    if (_items.remove(key) != null) notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
