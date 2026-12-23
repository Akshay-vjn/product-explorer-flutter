class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.thumbnail,
    required this.images,
    required this.availabilityStatus,
    required this.shippingInformation,
    required this.warrantyInformation,
    required this.returnPolicy,
    required this.sku,
    required this.tags,
  });

  final int id;
  final String title, description, category, brand, thumbnail;
  final String availabilityStatus, shippingInformation, warrantyInformation;
  final String returnPolicy, sku;
  final double price, discountPercentage, rating;
  final int stock;
  final List<String> images, tags;

  factory Product.fromJson(Map<String, dynamic> json) {
    String string(String key) => (json[key] as String?) ?? '';
    double number(String key) => (json[key] as num?)?.toDouble() ?? 0;
    return Product(
      id: (json['id'] as num).toInt(),
      title: string('title'),
      description: string('description'),
      category: string('category'),
      price: number('price'),
      discountPercentage: number('discountPercentage'),
      rating: number('rating'),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      brand: string('brand'),
      thumbnail: string('thumbnail'),
      images: (json['images'] as List<dynamic>? ?? [])
          .whereType<String>()
          .toList(growable: false),
      availabilityStatus: string('availabilityStatus'),
      shippingInformation: string('shippingInformation'),
      warrantyInformation: string('warrantyInformation'),
      returnPolicy: string('returnPolicy'),
      sku: string('sku'),
      tags: (json['tags'] as List<dynamic>? ?? []).whereType<String>().toList(
        growable: false,
      ),
    );
  }

  List<String> get gallery =>
      images.isNotEmpty ? images : (thumbnail.isNotEmpty ? [thumbnail] : []);
}
