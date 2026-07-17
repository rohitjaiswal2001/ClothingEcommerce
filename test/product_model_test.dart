import 'package:la_fetch_app/features/products/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Product.fromJson', () {
    test('parses a complete Fake Store payload', () {
      final Product product = Product.fromJson(<String, dynamic>{
        'id': 1,
        'title': 'Fjallraven Backpack',
        'price': 109.95,
        'description': 'Your perfect pack for everyday use.',
        'category': "men's clothing",
        'image': 'https://fakestoreapi.com/img/81fPKd-2AYL.jpg',
        'rating': <String, dynamic>{'rate': 3.9, 'count': 120},
      });

      expect(product.id, 1);
      expect(product.title, 'Fjallraven Backpack');
      expect(product.price, 109.95);
      expect(product.category, "men's clothing");
      expect(product.rating, 3.9);
      expect(product.ratingCount, 120);
    });

    test('integer price is converted to double', () {
      final Product product = Product.fromJson(<String, dynamic>{'id': 2, 'price': 15});
      expect(product.price, isA<double>());
      expect(product.price, 15.0);
    });

    test('missing or malformed fields fall back to safe defaults', () {
      final Product product = Product.fromJson(<String, dynamic>{'rating': 'oops'});

      expect(product.id, 0);
      expect(product.title, 'Untitled product');
      expect(product.price, 0);
      expect(product.description, '');
      expect(product.image, '');
      expect(product.rating, 0);
      expect(product.ratingCount, 0);
    });
  });
}
