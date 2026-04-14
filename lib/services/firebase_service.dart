// lib/services/firebase_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/shop_model.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ─── AUTH ───────────────────────────────────────────────
  static Future<UserCredential> signInWithPhone(String verificationId, String smsCode) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return await _auth.signInWithCredential(credential);
  }

  static Future<void> verifyPhone({
    required String phoneNumber,
    required Function(String) onCodeSent,
    required Function(String) onError,
    required Function(PhoneAuthCredential) onAutoVerified,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: onAutoVerified,
      verificationFailed: (e) => onError(e.message ?? 'Verification failed'),
      codeSent: (verificationId, _) => onCodeSent(verificationId),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  static Future<void> signOut() async => await _auth.signOut();

  static User? get currentUser => _auth.currentUser;
  static String? get currentUid => _auth.currentUser?.uid;

  // ─── SHOP ────────────────────────────────────────────────
  static Future<String> createShop(Shop shop) async {
    final doc = await _db.collection('shops').add(shop.toFirestore());
    // Link shop to user
    await _db.collection('users').doc(currentUid).set({
      'shopId': doc.id,
      'phone': shop.phone,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return doc.id;
  }

  static Future<Shop?> getShop(String shopId) async {
    final doc = await _db.collection('shops').doc(shopId).get();
    if (!doc.exists) return null;
    return Shop.fromFirestore(doc);
  }

  static Stream<Shop?> shopStream(String shopId) {
    return _db.collection('shops').doc(shopId).snapshots().map(
      (doc) => doc.exists ? Shop.fromFirestore(doc) : null,
    );
  }

  static Future<void> updateShopOnlineStatus(String shopId, bool isOnline) async {
    await _db.collection('shops').doc(shopId).update({'isOnline': isOnline});
  }

  static Future<String?> getUserShopId() async {
    final doc = await _db.collection('users').doc(currentUid).get();
    return doc.data()?['shopId'] as String?;
  }

  // ─── PRODUCTS ────────────────────────────────────────────
  static Future<String> addProduct(Product product) async {
    final doc = await _db.collection('products').add(product.toFirestore());
    return doc.id;
  }

  static Future<void> updateProduct(Product product) async {
    await _db.collection('products').doc(product.id).update(product.toFirestore());
  }

  static Future<void> deleteProduct(String productId) async {
    await _db.collection('products').doc(productId).delete();
  }

  static Future<void> updateStock(String productId, int newStock) async {
    await _db.collection('products').doc(productId).update({'stock': newStock});
  }

  static Stream<List<Product>> productsStream(String shopId) {
    return _db
        .collection('products')
        .where('shopId', isEqualTo: shopId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Product.fromFirestore(d)).toList());
  }

  // ─── ORDERS ──────────────────────────────────────────────
  static Future<String> createOrder(ShopOrder order) async {
    final doc = await _db.collection('orders').add(order.toFirestore());
    return doc.id;
  }

  static Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final Map<String, dynamic> update = {'status': status.name};
    if (status == OrderStatus.accepted) {
      update['acceptedAt'] = FieldValue.serverTimestamp();
    } else if (status == OrderStatus.delivered) {
      update['deliveredAt'] = FieldValue.serverTimestamp();
    }
    await _db.collection('orders').doc(orderId).update(update);
  }

  static Stream<List<ShopOrder>> ordersStream(String shopId) {
    return _db
        .collection('orders')
        .where('shopId', isEqualTo: shopId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ShopOrder.fromFirestore(d)).toList());
  }

  static Stream<List<ShopOrder>> pendingOrdersStream(String shopId) {
    return _db
        .collection('orders')
        .where('shopId', isEqualTo: shopId)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ShopOrder.fromFirestore(d)).toList());
  }

  // ─── ANALYTICS ───────────────────────────────────────────
  static Future<Map<String, dynamic>> getDailyStats(String shopId, DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snap = await _db
        .collection('orders')
        .where('shopId', isEqualTo: shopId)
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('createdAt', isLessThan: Timestamp.fromDate(endOfDay))
        .where('status', whereIn: ['delivered', 'accepted', 'preparing'])
        .get();

    final orders = snap.docs.map((d) => ShopOrder.fromFirestore(d)).toList();
    final revenue = orders.fold<double>(0, (sum, o) => sum + o.total);

    return {
      'totalOrders': orders.length,
      'revenue': revenue,
      'orders': orders,
    };
  }

  static Future<List<Map<String, dynamic>>> getWeeklyRevenue(String shopId) async {
    final List<Map<String, dynamic>> weekData = [];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime.now().subtract(Duration(days: i));
      final stats = await getDailyStats(shopId, day);
      weekData.add({
        'day': day,
        'revenue': stats['revenue'],
        'orders': stats['totalOrders'],
      });
    }
    return weekData;
  }
}
