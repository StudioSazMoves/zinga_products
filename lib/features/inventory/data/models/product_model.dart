// lib/features/inventory/data/models/product_model.dart

class ProductModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final int stock;
  final String? barcode;

  ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    this.barcode,
  });

  // App එකේ ඉඳන් Firebase එකට දාන්න
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'price': price,
      'stock': stock,
      'barcode': barcode ?? '',
      'updatedAt': DateTime.now(),
    };
  }

  // Firebase එකේ ඉඳන් App එකට ගන්න
  factory ProductModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ProductModel(
      id: documentId,
      name: map['name'] ?? 'Unknown Product',
      category: map['category'] ?? 'Uncategorized',
      price: (map['price'] ?? 0.0).toDouble(),
      stock: map['stock'] ?? 0,
      barcode: map['barcode'],
    );
  }
}