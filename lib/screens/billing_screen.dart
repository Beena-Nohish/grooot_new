// lib/screens/billing_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../utils/theme.dart';
import '../services/app_provider.dart';
import '../services/firebase_service.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  final Map<String, int> _cart = {}; // productId → quantity
  final _phoneCtrl = TextEditingController();
  bool _newSale = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        if (!_newSale) return _buildRecentSales(context, provider);
        return _buildNewSale(context, provider);
      },
    );
  }

  Widget _buildRecentSales(BuildContext context, AppProvider provider) {
    final offlineOrders = provider.orders
        .where((o) => o.isOffline)
        .take(10)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.bgGrey,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Offline Billing',
                      style: GoogleFonts.inter(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  Text('Bill walk-in customers · Sync inventory',
                      style: TextStyle(color: AppTheme.textGrey, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () => setState(() => _newSale = true),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Start New Sale',
                          style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Bill a walk-in customer — stock updates automatically',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.8), fontSize: 13)),
                      const SizedBox(height: 12),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text('→',
                            style: TextStyle(color: Colors.white, fontSize: 20)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Recent Sales',
                  style: GoogleFonts.inter(
                      fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: offlineOrders.isEmpty
                  ? Center(
                      child: Text('No offline sales yet',
                          style: TextStyle(color: AppTheme.textGrey)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: offlineOrders.length,
                      itemBuilder: (_, i) {
                        final o = offlineOrders[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      DateFormat('MMM d, h:mm a').format(o.createdAt),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      '${o.items.map((i) => i.productName).take(2).join(', ')} · ${o.items.length} items',
                                      style: TextStyle(
                                          color: AppTheme.textGrey, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('₹${o.total.toInt()}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16)),
                                  if (o.customerPhone.isNotEmpty)
                                    Text('✓ WhatsApp',
                                        style: TextStyle(
                                            color: AppTheme.success,
                                            fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewSale(BuildContext context, AppProvider provider) {
    final cartItems = provider.products
        .where((p) => _cart.containsKey(p.id))
        .toList();
    final total = cartItems.fold<double>(
        0, (sum, p) => sum + p.price * (_cart[p.id] ?? 0));

    return Scaffold(
      backgroundColor: AppTheme.bgGrey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() { _newSale = false; _cart.clear(); }),
        ),
        title: const Text('New Sale'),
        actions: [
          TextButton(
            onPressed: () => setState(() { _newSale = false; _cart.clear(); }),
            child: const Text('✕ Cancel',
                style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: AppTheme.textGrey),
                hintText: 'Search or scan product',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: () {},
                ),
              ),
              onChanged: (v) => setState(() {}),
            ),
          ),

          if (_cart.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SELECTED ITEMS',
                      style: TextStyle(
                          color: AppTheme.textGrey,
                          fontSize: 11,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: cartItems.map((product) {
                        final qty = _cart[product.id] ?? 0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              Text(_categoryEmoji(product.category),
                                  style: const TextStyle(fontSize: 28)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(product.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text(product.brand,
                                        style: TextStyle(
                                            color: AppTheme.textGrey,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                              _QtyControl(
                                qty: qty,
                                onDecrease: () => setState(() {
                                  if (qty <= 1) _cart.remove(product.id);
                                  else _cart[product.id] = qty - 1;
                                }),
                                onIncrease: () => setState(() =>
                                    _cart[product.id] = qty + 1),
                              ),
                              const SizedBox(width: 12),
                              Text('₹${(product.price * qty).toInt()}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Product list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: provider.products.length,
              itemBuilder: (_, i) {
                final p = provider.products[i];
                if (_cart.containsKey(p.id)) return const SizedBox.shrink();
                return GestureDetector(
                  onTap: () => setState(() => _cart[p.id] = 1),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(_categoryEmoji(p.category),
                            style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              Text(p.brand,
                                  style: TextStyle(
                                      color: AppTheme.textGrey, fontSize: 12)),
                            ],
                          ),
                        ),
                        Text('₹${p.price.toInt()}',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.add,
                              color: AppTheme.primary, size: 18),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    prefixIcon: Text('📱', style: TextStyle(fontSize: 20)),
                    hintText: 'Enter phone to send bill on WhatsApp',
                    helperText: '✓ Invoice will be sent automatically on WhatsApp',
                    helperStyle: TextStyle(color: AppTheme.primary),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    Text('₹${total.toInt()}',
                        style: GoogleFonts.inter(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _cart.isEmpty ? null : () => _generateBill(context, provider),
                  child: const Text('Generate Bill'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateBill(BuildContext context, AppProvider provider) async {
    final items = provider.products
        .where((p) => _cart.containsKey(p.id))
        .map((p) => OrderItem(
              productId: p.id,
              productName: p.name,
              brand: p.brand,
              quantity: _cart[p.id]!,
              price: p.price,
            ))
        .toList();

    final total = items.fold<double>(0, (s, i) => s + i.total);

    final order = ShopOrder(
      id: '',
      shopId: provider.shopId!,
      customerId: 'walk-in',
      customerName: 'Walk-in Customer',
      customerPhone: _phoneCtrl.text,
      deliveryAddress: 'In-store',
      items: items,
      subtotal: total,
      deliveryFee: 0,
      total: total,
      status: OrderStatus.delivered,
      paymentMethod: 'cash',
      isPaid: true,
      isOffline: true,
      createdAt: DateTime.now(),
    );

    await FirebaseService.createOrder(order);

    // Update stock for each product
    for (final item in items) {
      final product = provider.products.firstWhere((p) => p.id == item.productId);
      await FirebaseService.updateStock(
          product.id, product.stock - item.quantity);
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bill generated successfully! ✓'),
        backgroundColor: AppTheme.success,
      ),
    );
    setState(() { _newSale = false; _cart.clear(); });
  }

  String _categoryEmoji(String cat) {
    switch (cat) {
      case 'Staples': return '🌾';
      case 'Snacks': return '🍫';
      case 'Beverages': return '☕';
      default: return '📦';
    }
  }
}

class _QtyControl extends StatelessWidget {
  final int qty;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _QtyControl({
    required this.qty,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onDecrease,
            icon: const Icon(Icons.remove, size: 16, color: AppTheme.primary),
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
          ),
          Text('$qty', style: const TextStyle(
              fontWeight: FontWeight.w700, color: AppTheme.primary)),
          IconButton(
            onPressed: onIncrease,
            icon: const Icon(Icons.add, size: 16, color: AppTheme.primary),
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
          ),
        ],
      ),
    );
  }
}
