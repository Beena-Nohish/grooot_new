// lib/screens/orders_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/theme.dart';
import '../services/app_provider.dart';
import '../models/order_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final all = provider.orders;
        final active = provider.activeOrders;
        final pending = provider.pendingOrders;

        return Scaffold(
          backgroundColor: AppTheme.bgGrey,
          appBar: AppBar(
            title: const Text('Orders'),
            bottom: TabBar(
              controller: _tabCtrl,
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.textGrey,
              indicatorColor: AppTheme.primary,
              tabs: [
                Tab(text: 'Pending (${pending.length})'),
                Tab(text: 'Active (${active.length})'),
                const Tab(text: 'All'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabCtrl,
            children: [
              _OrderList(orders: pending, showActions: true),
              _OrderList(orders: active),
              _OrderList(orders: all),
            ],
          ),
        );
      },
    );
  }
}

class _OrderList extends StatelessWidget {
  final List<ShopOrder> orders;
  final bool showActions;

  const _OrderList({required this.orders, this.showActions = false});

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📋', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No orders here', style: TextStyle(color: AppTheme.textGrey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (_, i) => _OrderTile(
          order: orders[i], showActions: showActions),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final ShopOrder order;
  final bool showActions;

  const _OrderTile({required this.order, required this.showActions});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/order-detail', arguments: order),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primaryLight,
                  child: Text(
                    order.customerName.isNotEmpty
                        ? order.customerName[0].toUpperCase() : '?',
                    style: const TextStyle(
                        color: AppTheme.primary, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.customerName,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(
                        order.items.map((i) => i.productName).take(2).join(', '),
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
                        style: const TextStyle(fontWeight: FontWeight.w800,
                            fontSize: 16)),
                    Text(
                      DateFormat('hh:mm a').format(order.createdAt),
                      style: TextStyle(color: AppTheme.textGrey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),

            if (showActions) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.read<AppProvider>()
                          .updateOrderStatus(order.id, OrderStatus.cancelled),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        side: BorderSide(color: Colors.grey.shade300),
                        foregroundColor: AppTheme.textGrey,
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => context.read<AppProvider>()
                          .updateOrderStatus(order.id, OrderStatus.accepted),
                      style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 40)),
                      child: const Text('Accept ✓'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
