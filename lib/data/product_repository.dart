import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'product.dart';

class CatalogResult {
  const CatalogResult(this.products, {this.isOffline = false});
  final List<Product> products;
  final bool isOffline;
}

abstract class ProductRepository {
  Future<CatalogResult> loadProducts();
}

abstract class ProductCache {
  Future<String?> read();
  Future<void> write(String value);
}

class PreferencesProductCache implements ProductCache {
  PreferencesProductCache(this.preferences);
  static const key = 'cached_products_v1';
  final SharedPreferencesAsync preferences;
  @override
  Future<String?> read() => preferences.getString(key);
  @override
  Future<void> write(String value) => preferences.setString(key, value);
}

class ApiProductRepository implements ProductRepository {
  ApiProductRepository({required this.client, required this.cache});
  final http.Client client;
  final ProductCache cache;
  static final endpoint = Uri.https('dummyjson.com', '/products', {
    'limit': '0',
  });

  @override
  Future<CatalogResult> loadProducts() async {
    try {
      final response = await client
          .get(endpoint)
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw Exception('Server returned ${response.statusCode}');
      }
      final products = _parseProducts(response.body);
      try {
        await cache.write(response.body);
      } catch (_) {
        // Storage failure must not hide a successful network response.
      }
      return CatalogResult(products);
    } catch (_) {
      final cached = await cache.read();
      if (cached != null) {
        try {
          return CatalogResult(_parseProducts(cached), isOffline: true);
        } catch (_) {
          // Corrupt cache is handled like no cache.
        }
      }
      rethrow;
    }
  }

  List<Product> _parseProducts(String body) {
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final raw = decoded['products'] as List<dynamic>;
    return raw
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }
}
