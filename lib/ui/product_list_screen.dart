import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/product.dart';
import '../data/product_repository.dart';
import '../main.dart';
import 'product_card.dart';
import 'product_detail_screen.dart';
import 'status_panel.dart';
import 'theme.dart';

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  String query = '';
  String category = 'All';

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _header(context)),
            ...catalog.when(
              loading: () => [
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (_, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: StatusPanel(
                    icon: Icons.wifi_off_rounded,
                    title: 'Could not load products',
                    message: 'Check your connection and try again.',
                    onRetry: () => ref.invalidate(catalogProvider),
                  ),
                ),
              ],
              data: (result) => _catalogSlivers(context, result),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 18),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.grid_view_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),
            const SizedBox(width: 11),
            const Expanded(
              child: Text(
                'product explorer',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 19,
                  letterSpacing: -0.8,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Refresh products',
              onPressed: () => ref.invalidate(catalogProvider),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Find your next\nfavorite thing.',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'A little bit of everything, all in one place.',
              style: TextStyle(color: mutedInk, fontSize: 14),
            ),
            const SizedBox(height: 22),
            TextField(
              key: const Key('product-search'),
              onChanged: (value) => setState(() => query = value),
              decoration: InputDecoration(
                hintText: 'Search products',
                prefixIcon: const Icon(Icons.search, color: mutedInk),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(17),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    ],
  );

  List<Widget> _catalogSlivers(BuildContext context, CatalogResult result) {
    final products = result.products;
    if (products.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: StatusPanel(
            icon: Icons.inventory_2_outlined,
            title: 'No products yet',
            message: 'Check again in a moment.',
            onRetry: () => ref.invalidate(catalogProvider),
          ),
        ),
      ];
    }

    final categories = [
      'All',
      ...{for (final product in products) product.category},
    ];
    final activeCategory = categories.contains(category) ? category : 'All';
    final search = query.trim().toLowerCase();
    final visible = products
        .where((product) {
          final matchesCategory =
              activeCategory == 'All' || product.category == activeCategory;
          final matchesQuery =
              search.isEmpty ||
              product.title.toLowerCase().contains(search) ||
              product.brand.toLowerCase().contains(search) ||
              product.category.toLowerCase().contains(search);
          return matchesCategory && matchesQuery;
        })
        .toList(growable: false);

    return [
      if (result.isOffline) const SliverToBoxAdapter(child: _OfflineBanner()),
      SliverToBoxAdapter(
        child: SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = categories[index];
              final selected = item == activeCategory;
              return ChoiceChip(
                label: Text(_label(item)),
                selected: selected,
                onSelected: (_) => setState(() => category = item),
                showCheckmark: false,
                backgroundColor: Colors.white,
                selectedColor: accent,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : ink,
                  fontWeight: FontWeight.w700,
                ),
                side: BorderSide.none,
              );
            },
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Explore products',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Text(
                '${visible.length} items',
                style: const TextStyle(
                  color: mutedInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
      if (visible.isEmpty)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: StatusPanel(
            icon: Icons.search_off_rounded,
            title: 'No matches',
            message: 'Try a different search or category.',
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
          sliver: SliverGrid(
            key: const Key('product-grid'),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _columns(MediaQuery.sizeOf(context).width),
              crossAxisSpacing: 13,
              mainAxisSpacing: 13,
              mainAxisExtent: 274,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => _card(context, visible[index]),
              childCount: visible.length,
            ),
          ),
        ),
    ];
  }

  int _columns(double width) => width >= 700 ? 4 : (width < 360 ? 1 : 2);

  Widget _card(BuildContext context, Product product) => ProductCard(
    key: ValueKey(product.id),
    product: product,
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    ),
  );

  String _label(String value) => value == 'All'
      ? value
      : value
            .split('-')
            .map(
              (part) => part.isEmpty
                  ? part
                  : '${part[0].toUpperCase()}${part.substring(1)}',
            )
            .join(' ');
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(22, 0, 22, 14),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: paleGreen,
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Row(
      children: [
        Icon(Icons.cloud_off_outlined, size: 18, color: accent),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Offline · showing saved products',
            style: TextStyle(color: accent, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}
