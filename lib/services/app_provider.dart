// lib/services/app_provider.dart
import 'package:flutter/material.dart';
import '../models/shop_model.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import 'firebase_service.dart';

class AppProvider extends ChangeNotifier {
  Shop? _shop;
  List<Product> _products = [];
  List<ShopOrder> _orders = [];
  bool _loading = false;
  String? _shopId;

  Shop? get shop => _shop;
  List<Product> get products => _products;
  List<ShopOrder> get orders => _orders;
  bool get loading => _loading;
  String? get shopId => _shopId;

  List<Product> get lowStockProducts =>
      _products.where((p) => p.isLowStock).toList();
  List<Product> get outOfStockProducts =>
      _products.where((p) => p.isOutOfStock).toList();
  List<ShopOrder> get pendingOrders =>
      _orders.where((o) => o.status == OrderStatus.pending).toList();
  List<ShopOrder> get activeOrders => _orders
      .where((o) => [
            OrderStatus.accepted,
            OrderStatus.preparing,
            OrderStatus.outForDelivery
          ].contains(o.status))
      .toList();

  double get todayRevenue {
    final today = DateTime.now();
    return _orders
        .where((o) =>
            o.createdAt.year == today.year &&
            o.createdAt.month == today.month &&
            o.createdAt.day == today.day &&
            o.status == OrderStatus.delivered)
        .fold(0, (sum, o) => sum + o.total);
  }

  int get todayOrderCount {
    final today = DateTime.now();
    return _orders
        .where((o) =>
            o.createdAt.year == today.year &&
            o.createdAt.month == today.month &&
            o.createdAt.day == today.day)
        .length;
  }

  Future<void> initialize() async {
    _loading = true;
    notifyListeners();

    _shopId = await FirebaseService.getUserShopId();
    if (_shopId != null) {
      await _loadShop();
      _listenToProducts();
      _listenToOrders();
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> _loadShop() async {
    if (_shopId == null) return;
    FirebaseService.shopStream(_shopId!).listen((shop) {
      _shop = shop;
      notifyListeners();
    });
  }

  void _listenToProducts() {
    if (_shopId == null) return;
    FirebaseService.productsStream(_shopId!).listen((products) {
      _products = products;
      notifyListeners();
    });
  }

  void _listenToOrders() {
    if (_shopId == null) return;
    FirebaseService.ordersStream(_shopId!).listen((orders) {
      _orders = orders;
      notifyListeners();
    });
  }

  Future<void> setShopId(String id) async {
    _shopId = id;
    await _loadShop();
    _listenToProducts();
    _listenToOrders();
    notifyListeners();
  }

  Future<void> toggleOnlineStatus() async {
    if (_shop == null || _shopId == null) return;
    await FirebaseService.updateShopOnlineStatus(_shopId!, !_shop!.isOnline);
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await FirebaseService.updateOrderStatus(orderId, status);
  }

  List<Product> getProductsByCategory(String category) {
    if (category == 'All') return _products;
    return _products.where((p) => p.category == category).toList();
  }

  List<String> get categories {
    final cats = _products.map((p) => p.category).toSet().toList();
    cats.sort();
    return ['All', ...cats];
  }
}
