// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/theme.dart';
import '../services/app_provider.dart';
import '../models/order_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final shop = provider.shop;
        return Scaffold(
          backgroundColor: AppTheme.bgGrey,
          body: SafeArea(
            child: RefreshIndicator(
              color: AppTheme.primary,
              onRefresh: () => provider.initialize(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    // Header
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            shop?.name ?? 'My Shop 🏪',
                            style: GoogleFonts.inter(
                                fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: Stack(
                            children: [
                              const Icon(Icons.notifications_outlined, size: 26),
                              if (provider.pendingOrders.isNotEmpty)
                                Positioned(
                                  right: 0, top: 0,
                                  child: Container(
                                    width: 8, height: 8,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          width: 38, height: 38,
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              shop?.name.isNotEmpty == true
                                  ? shop!.name[0].toUpperCase()
                                  : 'G',
                              style: const TextStyle(
                                  color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Online/Offline toggle
                    GestureDetector(
                      onTap: () => provider.toggleOnlineStatus(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        child: Row(
                          children: [
                            Switch(
                              value: shop?.isOnline ?? false,
                              onChanged: (_) => provider.toggleOnlineStatus(),
                              activeColor: AppTheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  shop?.isOnline == true
                                      ? '● Online — Accepting orders'
                                      : '● Offline',
                                  style: TextStyle(
                                    color: shop?.isOnline == true
                                        ? AppTheme.primary : Colors.grey,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text('Tap to go ${shop?.isOnline == true ? 'offline' : 'online'}',
                                    style: TextStyle(
                                        color: AppTheme.textGrey, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Pending orders banner
                    if (provider.pendingOrders.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/orders'),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Text('⚡', style: TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${provider.pendingOrders.length} order${provider.pendingOrders.length > 1 ? 's' : ''} waiting for your response',
                                  style: TextStyle(
                                    color: AppTheme.warning,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios,
                                  size: 14, color: AppTheme.warning),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 14),

                    // Stats row
                    Row(
                      children: [
                        _StatCard(
                          label: "TODAY'S ORDERS",
                          value: provider.todayOrderCount.toString(),
                          sub: '↑ 3 more than yesterday',
                          subColor: AppTheme.success,
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          label: "TODAY'S REVENUE",
                          value: '₹${NumberFormat('#,##,###').format(provider.todayRevenue)}',
                          sub: '↑ ₹420 more',
                          subColor: AppTheme.success,
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Quick actions
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _QuickAction('📦', 'Add\nProduct', () =>
                              Navigator.pushNamed(context, '/add-product')),
                          _QuickAction('🧾', 'New\nSale', () =>
                              Navigator.pushNamed(context, '/billing')),
                          _QuickAction('📊', 'Analytics', () =>
                              Navigator.pushNamed(context, '/analytics')),
                          _QuickAction('⚙️', 'Settings', () => {}),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Recent Orders
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Recent Orders',
                            style: GoogleFonts.inter(
                                fontSize: 18, fontWeight: FontWeight.w700)),
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/orders'),
                          child: Text('View all →',
                              style: TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (provider.orders.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text('No orders yet. Share your shop!',
                              style: TextStyle(color: AppTheme.textGrey)),
                        ),
                      )
                    else
                      ...provider.orders.take(5).map((order) =>
                          _OrderCard(order: order)),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color subColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 11, color: AppTheme.textGrey,
                    letterSpacing: 0.5, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(sub, style: TextStyle(fontSize: 12, color: subColor)),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;

  const _QuickAction(this.emoji, this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 54, height: 54,
            decoration: BoxDecoration(
              color: AppTheme.bgGrey,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final ShopOrder order;

  const _OrderCard({required this.order});

  Color _statusColor() {
    switch (order.status) {
      case OrderStatus.pending: return AppTheme.warning;
      case OrderStatus.accepted:
      case OrderStatus.preparing: return Colors.blue;
      case OrderStatus.outForDelivery: return AppTheme.primary;
      case OrderStatus.delivered: return AppTheme.success;
      case OrderStatus.cancelled: return AppTheme.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/order-detail',
          arguments: order),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppTheme.primaryLight,
              child: Text(
                order.customerName.isNotEmpty
                    ? order.customerName[0].toUpperCase() : '?',
                style: TextStyle(
                    color: AppTheme.primary, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.customerName,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    '${order.items.map((i) => i.productName).take(2).join(', ')} · ${order.items.length} item${order.items.length > 1 ? 's' : ''}',
                    style: TextStyle(color: AppTheme.textGrey, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹${order.total.toInt()}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _statusColor().withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(order.statusLabel,
                      style: TextStyle(
                          color: _statusColor(),
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
