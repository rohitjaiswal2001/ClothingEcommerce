import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exceptions.dart';
import '../models/product.dart';

class ProductRepository {
  ProductRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<Product>> fetchProducts() async {
    final dynamic data = await _client.get(ApiConstants.products);
    if (data is! List) throw const DataParsingException();
    return data.whereType<Map<String, dynamic>>().map(Product.fromJson).toList();
  }

  Future<Product> fetchProductById(int id) async {
    final dynamic data = await _client.get(ApiConstants.productById(id));
    if (data is! Map<String, dynamic>) throw const DataParsingException();
    return Product.fromJson(data);
  }

  Future<List<Product>> fetchProductsByCategory(String category) async {
    final dynamic data = await _client.get('${ApiConstants.products}/category/$category');
    if (data is! List) throw const DataParsingException();
    return data.whereType<Map<String, dynamic>>().map(Product.fromJson).toList();
  }

  Future<List<String>> fetchCategories() async {
    final dynamic data = await _client.get(ApiConstants.categories);
    if (data is! List) throw const DataParsingException();
    return data.whereType<String>().toList();
  }
}
