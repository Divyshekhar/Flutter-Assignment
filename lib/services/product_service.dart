import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import '../models/product_response.dart';

class ProductService {
  static const String _baseUrl = 'https://dummyjson.com/products';
  static const String _cacheKey = 'cached_products';

  Future<ProductResponse> fetchProducts({
    required int skip,
    required int limit,
    String search = '',
    String category = 'All',
  }) async {
    final Uri uri;

    if (search.trim().isNotEmpty) {
      uri = Uri.parse('$_baseUrl/search').replace(
        queryParameters: {
          'q': search.trim(),
          'limit': '$limit',
          'skip': '$skip',
        },
      );
    } else if (category != 'All') {
      uri = Uri.parse('$_baseUrl/category/$category').replace(
        queryParameters: {
          'limit': '$limit',
          'skip': '$skip',
        },
      );
    } else {
      uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'limit': '$limit',
          'skip': '$skip',
        },
      );
    }

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Could not load products');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final productResponse = ProductResponse.fromJson(data);

    if (skip == 0 && search.trim().isEmpty && category == 'All') {
      await _saveCache(productResponse.products);
    }

    return productResponse;
  }

  Future<List<String>> fetchCategories() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/categories'));
      if (response.statusCode != 200) {
        return ['All'];
      }

      final List<dynamic> data = jsonDecode(response.body);
      final categories = data.map((item) {
        if (item is String) return item;
        if (item is Map<String, dynamic>) return item['slug']?.toString() ?? '';
        return '';
      }).where((item) => item.isNotEmpty).toList();

      return ['All', ...categories];
    } catch (_) {
      return ['All'];
    }
  }

  Future<void> _saveCache(List<Product> products) async {
    final prefs = await SharedPreferences.getInstance();
    final data = products.map((product) => product.toJson()).toList();
    await prefs.setString(_cacheKey, jsonEncode(data));
  }

  Future<List<Product>> getCachedProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached == null) return [];

    final List<dynamic> data = jsonDecode(cached);
    return data
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
