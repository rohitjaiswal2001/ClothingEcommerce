import 'package:la_fetch_app/features/cart/models/cart_item.dart';
import 'package:la_fetch_app/features/cart/providers/cart_provider.dart';
import 'package:la_fetch_app/features/products/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

Product _product({int id = 1, double price = 10.0}) => Product(
      id: id,
      title: 'Test product $id',
      price: price,
      description: 'desc',
      category: 'test',
      image: '',
      rating: 4.5,
      ratingCount: 10,
    );

void main() {
  group('CartProvider', () {
    test('adding the same product twice bumps quantity, not line count', () {
      final CartProvider cart = CartProvider();
      cart.add(_product());
      cart.add(_product());

      expect(cart.items.length, 1);
      expect(cart.quantityOf(1), 2);
      expect(cart.totalQuantity, 2);
    });

    test('same product in different sizes forms separate lines', () {
      final CartProvider cart = CartProvider();
      cart.add(_product(), size: 'M');
      cart.add(_product(), size: 'M');
      cart.add(_product(), size: 'L');

      expect(cart.items.length, 2);
      expect(cart.quantityOf(1, size: 'M'), 2);
      expect(cart.quantityOf(1, size: 'L'), 1);
      expect(cart.quantityOf(1), 0); // No size-less line exists.
      expect(cart.totalQuantity, 3);
    });

    test('subtotal sums price x quantity across lines', () {
      final CartProvider cart = CartProvider();
      cart.add(_product(id: 1, price: 10.50));
      cart.add(_product(id: 1, price: 10.50));
      cart.add(_product(id: 2, price: 5.25));

      expect(cart.subtotal, closeTo(26.25, 0.001));
    });

    test('decrementing the last unit removes the line', () {
      final CartProvider cart = CartProvider();
      cart.add(_product());
      cart.decrement(CartItem.keyFor(1, null));

      expect(cart.isEmpty, isTrue);
    });

    test('increment / decrement adjust quantity for the right size line', () {
      final CartProvider cart = CartProvider();
      cart.add(_product(), size: 'M');
      cart.add(_product(), size: 'L');

      final String keyM = CartItem.keyFor(1, 'M');
      cart.increment(keyM);
      cart.increment(keyM);
      cart.decrement(keyM);

      expect(cart.quantityOf(1, size: 'M'), 2);
      expect(cart.quantityOf(1, size: 'L'), 1);
    });

    test('remove and clear empty the cart', () {
      final CartProvider cart = CartProvider();
      cart.add(_product(id: 1));
      cart.add(_product(id: 2));

      cart.remove(CartItem.keyFor(1, null));
      expect(cart.items.length, 1);

      cart.clear();
      expect(cart.isEmpty, isTrue);
      expect(cart.subtotal, 0);
    });
  });
}
