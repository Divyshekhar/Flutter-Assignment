import 'product.dart';

class ProductResponse {
  const ProductResponse({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    final items = List<Map<String, dynamic>>.from(json['products'] ?? const []);
    return ProductResponse(
      products: items.map(Product.fromJson).toList(),
      total: json['total'] ?? 0,
      skip: json['skip'] ?? 0,
      limit: json['limit'] ?? 0,
    );
  }
}
