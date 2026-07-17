/// Parsing is defensive: any missing or mistyped field falls back to a safe
/// default, so one malformed product can never crash the whole list.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
    required this.ratingCount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final Object? rating = json['rating'];

    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Untitled product',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'uncategorised',
      image: json['image'] as String? ?? '',
      rating: rating is Map<String, dynamic> ? (rating['rate'] as num?)?.toDouble() ?? 0 : 0,
      ratingCount: rating is Map<String, dynamic> ? (rating['count'] as num?)?.toInt() ?? 0 : 0,
    );
  }

  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final double rating;
  final int ratingCount;

  /// The Fake Store API carries no size data, so sizes are offered
  /// client-side, gated on this category check.
  bool get isApparel => category.toLowerCase().contains('clothing');

  /// The API only ever returns one photo per product, but the PDP gallery
  /// is built against a list so it already supports multiple images if a
  /// future data source provides them.
  List<String> get images => image.isEmpty ? const <String>[] : <String>[image];
}
