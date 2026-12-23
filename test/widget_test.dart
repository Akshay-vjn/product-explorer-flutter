import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:products/data/product.dart';
import 'package:products/data/product_repository.dart';
import 'package:products/main.dart';

const lamp = Product(
  id: 1,
  title: 'Sample Lamp',
  description: 'A warm lamp for your desk.',
  category: 'home-decoration',
  price: 19.95,
  discountPercentage: 12.5,
  rating: 4.6,
  stock: 8,
  brand: 'Bright',
  thumbnail: '',
  images: ['', ''],
  availabilityStatus: 'In Stock',
  shippingInformation: 'Ships tomorrow',
  warrantyInformation: 'One year',
  returnPolicy: '30 days',
  sku: 'LAMP1',
  tags: ['lighting'],
);

class FakeRepository implements ProductRepository {
  FakeRepository(this.load);
  Future<CatalogResult> Function() load;
  int calls = 0;
  @override
  Future<CatalogResult> loadProducts() {
    calls++;
    return load();
  }
}

Widget appWith(FakeRepository repository) => ProviderScope(
  overrides: [productRepositoryProvider.overrideWithValue(repository)],
  child: const ProductExplorerApp(),
);

void main() {
  testWidgets('shows loading then an empty state', (tester) async {
    final completer = Completer<CatalogResult>();
    await tester.pumpWidget(appWith(FakeRepository(() => completer.future)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.complete(const CatalogResult([]));
    await tester.pumpAndSettle();
    expect(find.text('No products yet'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('shows error and retries successfully', (tester) async {
    var shouldFail = true;
    final repository = FakeRepository(() async {
      if (shouldFail) throw Exception('offline');
      return const CatalogResult([lamp]);
    });
    await tester.pumpWidget(appWith(repository));
    await tester.pumpAndSettle();
    expect(find.text('Could not load products'), findsOneWidget);
    shouldFail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Sample Lamp'), findsOneWidget);
    expect(repository.calls, 2);
  });

  testWidgets('filters catalogue and opens details', (tester) async {
    final repository = FakeRepository(() async => const CatalogResult([lamp]));
    await tester.pumpWidget(appWith(repository));
    await tester.pumpAndSettle();
    expect(find.text('Sample Lamp'), findsOneWidget);
    expect(find.text('HOME-DECORATION'), findsOneWidget);
    expect(find.text('\$19.95'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('product-search')), 'missing');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('product-search')), 'lamp');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sample Lamp'));
    await tester.pumpAndSettle();
    expect(find.text('Product details'), findsOneWidget);
    expect(find.text('A warm lamp for your desk.'), findsOneWidget);
    expect(find.text('Brand'), findsOneWidget);
    expect(find.text('Bright'), findsOneWidget);
    expect(find.byKey(const Key('product-gallery')), findsOneWidget);
  });

  testWidgets('labels cached products as offline', (tester) async {
    await tester.pumpWidget(
      appWith(
        FakeRepository(
          () async => const CatalogResult([lamp], isOffline: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Offline · showing saved products'), findsOneWidget);
  });
}
