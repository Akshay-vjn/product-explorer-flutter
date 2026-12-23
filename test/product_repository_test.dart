import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:products/data/product_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const sampleJson =
    '''{"products":[{"id":1,"title":"Sample Lamp","description":"A warm lamp.","category":"home-decoration","price":19.95,"discountPercentage":12.5,"rating":4.6,"stock":8,"brand":"Bright","thumbnail":"","images":["a.jpg","b.jpg"],"availabilityStatus":"In Stock","shippingInformation":"Ships tomorrow","warrantyInformation":"One year","returnPolicy":"30 days","sku":"LAMP1","tags":["lighting"]}]}''';

class MemoryCache implements ProductCache {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String value) async => this.value = value;
}

void main() {
  test('saved catalogue survives a new cache instance', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final first = PreferencesProductCache(SharedPreferencesAsync());
    await first.write(sampleJson);
    final second = PreferencesProductCache(SharedPreferencesAsync());
    expect(await second.read(), sampleJson);
  });

  test('loads and parses products, then caches the response', () async {
    final cache = MemoryCache();
    final repository = ApiProductRepository(
      client: MockClient((request) async {
        expect(request.url.path, '/products');
        expect(request.url.queryParameters['limit'], '0');
        return http.Response(sampleJson, 200);
      }),
      cache: cache,
    );
    final result = await repository.loadProducts();
    expect(result.isOffline, isFalse);
    expect(result.products, hasLength(1));
    expect(result.products.first.title, 'Sample Lamp');
    expect(result.products.first.price, 19.95);
    expect(result.products.first.gallery, ['a.jpg', 'b.jpg']);
    expect(cache.value, sampleJson);
  });

  test('uses saved catalogue when network fails', () async {
    final cache = MemoryCache()..value = sampleJson;
    final repository = ApiProductRepository(
      client: MockClient((_) async => http.Response('Unavailable', 503)),
      cache: cache,
    );
    final result = await repository.loadProducts();
    expect(result.isOffline, isTrue);
    expect(result.products.single.brand, 'Bright');
  });

  test('throws when network fails without valid saved data', () async {
    final cache = MemoryCache()..value = 'broken json';
    final repository = ApiProductRepository(
      client: MockClient((_) async => http.Response('Unavailable', 503)),
      cache: cache,
    );
    expect(repository.loadProducts(), throwsException);
  });

  test('accepts an empty catalogue', () async {
    final repository = ApiProductRepository(
      client: MockClient((_) async => http.Response('{"products":[]}', 200)),
      cache: MemoryCache(),
    );
    expect((await repository.loadProducts()).products, isEmpty);
  });
}
