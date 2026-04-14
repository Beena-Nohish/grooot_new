// lib/models/product_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final double? comparePrice;
  final int stock;
  final int alertBelow;
  final String? imageUrl;
  final String shopId;
  final bool isActive;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    this.comparePrice,
    required this.stock,
    required this.alertBelow,
    this.imageUrl,
    required this.shopId,
    this.isActive = true,
    required this.createdAt,
  });

  bool get isLowStock => stock > 0 && stock <= alertBelow;
  bool get isOutOfStock => stock == 0;

  String get stockStatus {
    if (isOutOfStock) return 'out';
    if (isLowStock) return 'low';
    return 'ok';
  }

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: data['name'] ?? '',
      brand: data['brand'] ?? '',
      category: data['category'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      comparePrice: data['comparePrice']?.toDouble(),
      stock: data['stock'] ?? 0,
      alertBelow: data['alertBelow'] ?? 5,
      imageUrl: data['imageUrl'],
      shopId: data['shopId'] ?? '',
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'brand': brand,
      'category': category,
      'price': price,
      'comparePrice': comparePrice,
      'stock': stock,
      'alertBelow': alertBelow,
      'imageUrl': imageUrl,
      'shopId': shopId,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Product copyWith({
    String? name,
    String? brand,
    String? category,
    double? price,
    double? comparePrice,
    int? stock,
    int? alertBelow,
    String? imageUrl,
    bool? isActive,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      price: price ?? this.price,
      comparePrice: comparePrice ?? this.comparePrice,
      stock: stock ?? this.stock,
      alertBelow: alertBelow ?? this.alertBelow,
      imageUrl: imageUrl ?? this.imageUrl,
      shopId: shopId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}
