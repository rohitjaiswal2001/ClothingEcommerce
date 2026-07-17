import 'package:flutter/foundation.dart';

import '../../../core/network/api_exceptions.dart';
import '../../../core/state/load_status.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider({ProductRepository? repository})
    : _repository = repository ?? ProductRepository();

  final ProductRepository _repository;

  LoadStatus _status = LoadStatus.initial;
  List<Product> _allProducts = const [];
  List<String> _categories = const [];
  String? _selectedCategory;
  String _errorMessage = '';

  final Map<String?, List<Product>> _categoryProductsCache = {};
  int _visibleCount = 6;
  bool _isLoadingMore = false;

  LoadStatus get status => _status;
  List<String> get categories => _categories;
  String? get selectedCategory => _selectedCategory;
  String get errorMessage => _errorMessage;
  bool get isLoadingMore => _isLoadingMore;

  List<Product> get products {
    final List<Product> list =
        _categoryProductsCache[_selectedCategory] ?? const [];
    return list.take(_visibleCount).toList();
  }

  int get totalProductCount => _allProducts.length;

  Map<String, int> get categoryCounts {
    final Map<String, int> counts = <String, int>{};
    for (final Product p in _allProducts) {
      counts[p.category] = (counts[p.category] ?? 0) + 1;
    }
    return counts;
  }

  bool get hasMore {
    final List<Product> list =
        _categoryProductsCache[_selectedCategory] ?? const [];
    return _visibleCount < list.length;
  }

  Future<void> loadProducts() async {
    _status = LoadStatus.loading;
    _errorMessage = '';
    _categoryProductsCache.clear();
    _visibleCount = 6;
    _isLoadingMore = false;
    notifyListeners();

    try {
      final List<dynamic> results =
          await Future.wait<dynamic>(<Future<dynamic>>[
            _repository.fetchProducts(),
            _fetchCategoriesSafely(),
            Future<void>.delayed(const Duration(milliseconds: 500)),
          ]);
      _allProducts = results[0] as List<Product>;
      _categories = results[1] as List<String>;

      if (_categories.isEmpty) {
        _categories = _allProducts
            .map((Product p) => p.category)
            .toSet()
            .toList();
      }

      _categoryProductsCache[null] = _allProducts;
      _status = LoadStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LoadStatus.failure;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      _status = LoadStatus.failure;
    }
    notifyListeners();
  }

  Future<List<String>> _fetchCategoriesSafely() async {
    try {
      return await _repository.fetchCategories();
    } on ApiException {
      return const <String>[];
    }
  }

  Future<void> selectCategory(String? category) async {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _visibleCount = 6;

    _status = LoadStatus.loading;
    _errorMessage = '';
    notifyListeners();

    // Add 500ms delay to let the shimmer play
    await Future<void>.delayed(const Duration(milliseconds: 500));

    if (_categoryProductsCache.containsKey(category)) {
      _status = LoadStatus.success;
      notifyListeners();
      return;
    }

    try {
      if (category == null) {
        final List<Product> list = await _repository.fetchProducts();
        _categoryProductsCache[null] = list;
      } else {
        final List<Product> list = await _repository.fetchProductsByCategory(
          category,
        );
        _categoryProductsCache[category] = list;
      }
      _status = LoadStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LoadStatus.failure;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      _status = LoadStatus.failure;
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 600));

    final List<Product> list =
        _categoryProductsCache[_selectedCategory] ?? const [];
    _visibleCount = (_visibleCount + 6).clamp(0, list.length);
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> refresh() => loadProducts();
}
