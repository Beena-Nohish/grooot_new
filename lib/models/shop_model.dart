// lib/models/shop_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Shop {
  final String id;
  final String name;
  final String ownerName;
  final String phone;
  final String address;
  final String category;
  final String? logoUrl;
  final bool isOnline;
  final bool isVerified;
  final double rating;
  final int totalRatings;
  final double deliveryFee;
  final int minOrder;
  final int deliveryMinutes;
  final String plan; // starter, growth, pro
  final DateTime createdAt;

  Shop({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.phone,
    required this.address,
    required this.category,
    this.logoUrl,
    this.isOnline = true,
    this.isVerified = false,
    this.rating = 0.0,
    this.totalRatings = 0,
    this.deliveryFee = 25,
    this.minOrder = 100,
    this.deliveryMinutes = 30,
    this.plan = 'starter',
    required this.createdAt,
  });

  factory Shop.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Shop(
      id: doc.id,
      name: data['name'] ?? '',
      ownerName: data['ownerName'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      category: data['category'] ?? 'Grocery & Kirana',
      logoUrl: data['logoUrl'],
      isOnline: data['isOnline'] ?? true,
      isVerified: data['isVerified'] ?? false,
      rating: (data['rating'] ?? 0.0).toDouble(),
      totalRatings: data['totalRatings'] ?? 0,
      deliveryFee: (data['deliveryFee'] ?? 25).toDouble(),
      minOrder: data['minOrder'] ?? 100,
      deliveryMinutes: data['deliveryMinutes'] ?? 30,
      plan: data['plan'] ?? 'starter',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'ownerName': ownerName,
      'phone': phone,
      'address': address,
      'category': category,
      'logoUrl': logoUrl,
      'isOnline': isOnline,
      'isVerified': isVerified,
      'rating': rating,
      'totalRatings': totalRatings,
      'deliveryFee': deliveryFee,
      'minOrder': minOrder,
      'deliveryMinutes': deliveryMinutes,
      'plan': plan,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
