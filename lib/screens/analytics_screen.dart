// lib/screens/analytics_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/theme.dart';
import '../services/app_provider.dart';
import '../models/order_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final orders = provider.orders;
        final deliveredOrders = orders
            .where((o) => o.status == OrderStatus.delivered)
            .toList();

        // Weekly data
        final Map<int, double> weeklyRevenue = {};
        final Map<int, int> weeklyOrders = {};
        for (int i = 0; i < 7; i++) {
          weeklyRevenue[i] = 0;
          weeklyOrders[i] = 0;
        }
        final now = DateTime.now();
        for (final order in deliveredOrders) {
          final diff = now.difference(order.createdAt).inDays;
          if (diff < 7) {
            weeklyRevenue[6 - diff] = (weeklyRevenue[6 - diff] ?? 0) + order.total;
            weeklyOrders[6 - diff] = (weeklyOrders[6 - diff] ?? 0) + 1;
          }
        }

        final totalRevenue = deliveredOrders.fold<double>(0, (s, o) => s + o.total);
        final totalOrders = orders.length;
        final avgOrderValue = totalOrders > 0 ? totalRevenue / totalOrders : 0;

        // Best selling product
        final Map<String, int> productSales = {};
        for (final order in orders) {
          for (final item in order.items) {
            productSales[item.productName] =
                (productSales[item.productName] ?? 0) + item.quantity;
          }
        }
        final sortedProducts = productSales.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return Scaffold(
          backgroundColor: AppTheme.bgGrey,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Analytics',
                      style: GoogleFonts.inter(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),

                  // Summary cards
                  Row(
                    children: [
                      _MetricCard('Total Revenue',
                          '₹${NumberFormat('#,##,###').format(totalRevenue)}',
                          '📈'),
                      const SizedBox(width: 12),
                      _MetricCard('Total Orders',
                          totalOrders.toString(), '📦'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _MetricCard('Avg Order Value',
                          '₹${avgOrderValue.toStringAsFixed(0)}', '💰'),
                      const SizedBox(width: 12),
                      _MetricCard('Products',
                          provider.products.length.toString(), '🛒'),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Revenue chart
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Revenue (Last 7 Days)',
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 180,
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              maxY: weeklyRevenue.values.isEmpty
                                  ? 100
                                  : (weeklyRevenue.values.reduce((a, b) =>
                                              a > b ? a : b) *
                                          1.2),
                              barTouchData: BarTouchData(enabled: false),
                              titlesData: FlTitlesData(
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (val, meta) {
                                      final day = now.subtract(
                                          Duration(days: 6 - val.toInt()));
                                      return Text(
                                        DateFormat('E').format(day),
                                        style: TextStyle(
                                            color: AppTheme.textGrey,
                                            fontSize: 11),
                                      );
                                    },
                                  ),
                                ),
                                leftTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                              ),
                              gridData: const FlGridData(show: false),
                              borderData: FlBorderData(show: false),
                              barGroups: List.generate(7, (i) {
                                return BarChartGroupData(
                                  x: i,
                                  barRods: [
                                    BarChartRodData(
                                      toY: weeklyRevenue[i] ?? 0,
                                      color: AppTheme.primary,
                                      width: 28,
                                      borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(6)),
                                    ),
                                  ],
                                );
                              }),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Inventory status
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Inventory Health',
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _InvStat('Total SKUs',
                                provider.products.length.toString(),
                                AppTheme.primary),
                            _InvStat('Low Stock',
                                provider.lowStockProducts.length.toString(),
                                AppTheme.warning),
                            _InvStat('Out of Stock',
                                provider.outOfStockProducts.length.toString(),
                                AppTheme.error),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Best sellers
                  if (sortedProducts.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Best Sellers',
                              style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w700, fontSize: 15)),
                          const SizedBox(height: 12),
                          ...sortedProducts.take(5).map((e) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    Expanded(child: Text(e.key,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500))),
                                    Text('${e.value} sold',
                                        style: TextStyle(
                                            color: AppTheme.textGrey,
                                            fontSize: 13)),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;

  const _MetricCard(this.label, this.value, this.emoji);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 20, fontWeight: FontWeight.w800)),
            Text(label,
                style: TextStyle(color: AppTheme.textGrey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _InvStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InvStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w800, color: color)),
          Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textGrey, fontSize: 12)),
        ],
      ),
    );
  }
}
