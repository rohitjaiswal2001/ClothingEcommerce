import 'package:flutter/foundation.dart';

import '../../../core/network/api_exceptions.dart';
import '../../../core/state/load_status.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

/// Screen-scoped: created per PDP navigation, disposed with the route.
///
/// Opened from the PLP, [initialProduct] renders immediately while
/// GET /products/{id} refreshes in the background; opened without one (e.g.
/// a deep link) it fetches cold, with a shimmer.
class ProductDetailsProvider extends ChangeNotifier {
  ProductDetailsProvider(
    this.productId, {
    Product? initialProduct,
    ProductRepository? repository,
  })  : _product = initialProduct,
        _status = initialProduct != null ? LoadStatus.success : LoadStatus.initial,
        _repository = repository ?? ProductRepository();

  static const List<String> apparelSizes = <String>['XS', 'S', 'M', 'L', 'XL'];

  final int productId;
  final ProductRepository _repository;

  LoadStatus _status;
  Product? _product;
  String _errorMessage = '';
  String? _selectedSize;

  LoadStatus get status => _status;
  Product? get product => _product;
  String get errorMessage => _errorMessage;
  String? get selectedSize => _selectedSize;

  Future<void> load() async {
    final bool hasData = _product != null;
    if (!hasData) {
      _status = LoadStatus.loading;
      _errorMessage = '';
      notifyListeners();
    }

    try {
      _product = await _repository.fetchProductById(productId);
      _status = LoadStatus.success;
    } on ApiException catch (e) {
      if (hasData) return;
      _errorMessage = e.message;
      _status = LoadStatus.failure;
    } catch (_) {
      if (hasData) return;
      _errorMessage = 'Something went wrong. Please try again.';
      _status = LoadStatus.failure;
    }
    notifyListeners();
  }

  void selectSize(String size) {
    if (_selectedSize == size) return;
    _selectedSize = size;
    notifyListeners();
  }
}
