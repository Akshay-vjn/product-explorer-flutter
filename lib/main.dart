import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'data/product_repository.dart';
import 'ui/product_list_screen.dart';
import 'ui/theme.dart';

void main() => runApp(const ProviderScope(child: ProductExplorerApp()));

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return ApiProductRepository(
    client: client,
    cache: PreferencesProductCache(SharedPreferencesAsync()),
  );
});

final catalogProvider = FutureProvider<CatalogResult>(
  (ref) => ref.watch(productRepositoryProvider).loadProducts(),
  retry: (_, _) => null,
);

class ProductExplorerApp extends StatelessWidget {
  const ProductExplorerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Product Explorer',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    home: const ProductListScreen(),
  );
}
