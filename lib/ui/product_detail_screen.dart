import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/product.dart';
import 'product_image.dart';
import 'theme.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.product});
  final Product product;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int imageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final gallery = product.gallery;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Product details',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 30),
        children: [
          Container(
            height: 335,
            margin: const EdgeInsets.fromLTRB(22, 12, 22, 0),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F3EF),
              borderRadius: BorderRadius.circular(26),
            ),
            clipBehavior: Clip.antiAlias,
            child: gallery.isEmpty
                ? const ProductImage(url: '')
                : PageView.builder(
                    key: const Key('product-gallery'),
                    itemCount: gallery.length,
                    onPageChanged: (index) =>
                        setState(() => imageIndex = index),
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.all(28),
                      child: index == 0
                          ? Hero(
                              tag: 'product-${product.id}',
                              child: ProductImage(url: gallery[index]),
                            )
                          : ProductImage(url: gallery[index]),
                    ),
                  ),
          ),
          if (gallery.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 13),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < gallery.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == imageIndex ? 22 : 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == imageIndex
                            ? accent
                            : const Color(0xFFCAD3CD),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.category.toUpperCase(),
                  style: const TextStyle(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFE7AA36),
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 14),
                    const Icon(
                      Icons.inventory_2_outlined,
                      color: mutedInk,
                      size: 18,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${product.stock} in stock',
                      style: const TextStyle(color: mutedInk),
                    ),
                  ],
                ),
                const SizedBox(height: 23),
                Row(
                  children: [
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 29,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    if (product.discountPercentage > 0) ...[
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: paleGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${product.discountPercentage.toStringAsFixed(0)}% OFF',
                          style: const TextStyle(
                            color: accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 26),
                const Divider(),
                const SizedBox(height: 20),
                Text(
                  'About this product',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  product.description.isEmpty
                      ? 'No description available.'
                      : product.description,
                  style: const TextStyle(
                    color: mutedInk,
                    height: 1.6,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Product information',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                if (product.brand.isNotEmpty)
                  _InfoRow(label: 'Brand', value: product.brand),
                _InfoRow(label: 'Category', value: product.category),
                if (product.sku.isNotEmpty)
                  _InfoRow(label: 'SKU', value: product.sku),
                if (product.availabilityStatus.isNotEmpty)
                  _InfoRow(
                    label: 'Availability',
                    value: product.availabilityStatus,
                  ),
                if (product.shippingInformation.isNotEmpty)
                  _InfoRow(
                    label: 'Shipping',
                    value: product.shippingInformation,
                  ),
                if (product.warrantyInformation.isNotEmpty)
                  _InfoRow(
                    label: 'Warranty',
                    value: product.warrantyInformation,
                  ),
                if (product.returnPolicy.isNotEmpty)
                  _InfoRow(label: 'Returns', value: product.returnPolicy),
                if (product.tags.isNotEmpty)
                  _InfoRow(label: 'Tags', value: product.tags.join(', ')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 106,
          child: Text(label, style: const TextStyle(color: mutedInk)),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}
