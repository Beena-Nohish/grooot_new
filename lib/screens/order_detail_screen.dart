// lib/screens/order_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/theme.dart';
import '../models/order_model.dart';
import '../services/app_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final order = ModalRoute.of(context)!.settings.arguments as ShopOrder;

    final steps = [
      OrderStatus.pending,
      OrderStatus.accepted,
      OrderStatus.preparing,
      OrderStatus.delivered,
    ];
    final currentStep = steps.indexOf(order.status);

    return Scaffold(
      backgroundColor: AppTheme.bgGrey,
      appBar: AppBar(
        title: Text('#GR-${order.id.substring(0, 6).toUpperCase()}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Status stepper
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  _StepDot(label: 'Placed', done: currentStep >= 0,
                      active: currentStep == 0),
                  _StepLine(done: currentStep >= 1),
                  _StepDot(label: 'Accepted', done: currentStep >= 1,
                      active: currentStep == 1),
                  _StepLine(done: currentStep >= 2),
                  _StepDot(label: 'Preparing', done: currentStep >= 2,
                      active: currentStep == 2, isHourglass: currentStep == 2),
                  _StepLine(done: currentStep >= 3),
                  _StepDot(label: 'Delivered', done: currentStep >= 3),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Customer info
            _Card(children: [
              Row(children: [
                const Icon(Icons.person_outline, size: 16, color: AppTheme.textGrey),
                const SizedBox(width: 6),
                Text('CUSTOMER',
                    style: TextStyle(
                        color: AppTheme.textGrey,
                        fontSize: 11,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 12),
              Text(order.customerName,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 4),
              Text(order.deliveryAddress,
                  style: TextStyle(color: AppTheme.textGrey, height: 1.4)),
              const SizedBox(height: 10),
              if (order.customerPhone.isNotEmpty)
                GestureDetector(
                  onTap: () {},
                  child: const Text('📞 Call (masked)',
                      style: TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w600)),
                ),
            ]),

            const SizedBox(height: 14),

            // Order items
            _Card(children: [
              Text('ORDER ITEMS',
                  style: TextStyle(
                      color: AppTheme.textGrey,
                      fontSize: 11,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              ...order.items.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                              child: Text('🛒',
                                  style: TextStyle(fontSize: 22))),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.productName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              Text(
                                  '${item.brand} · ${item.quantity > 1 ? '${item.quantity}×' : ''}',
                                  style: TextStyle(
                                      color: AppTheme.textGrey,
                                      fontSize: 12)),
                            ],
                          ),
                        ),
                        Text('₹${item.total.toInt()}',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  )),
            ]),

            const SizedBox(height: 14),

            // Payment summary
            _Card(children: [
              Row(
                children: [
                  const Text('💳 ',
                      style: TextStyle(fontSize: 16)),
                  Text('Paid via ${order.paymentMethod.toUpperCase()}',
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(order.isPaid ? 'Paid' : 'Pending',
                        style: TextStyle(
                            color: order.isPaid
                                ? AppTheme.success : AppTheme.warning,
                            fontWeight: FontWeight.w600,
                            fontSize: 12)),
                  ),
                ],
              ),
              const Divider(height: 20),
              _SummaryRow('Subtotal', '₹${order.subtotal.toInt()}'),
              const SizedBox(height: 6),
              _SummaryRow('Delivery fee',
                  order.deliveryFee == 0 ? 'Free' : '₹${order.deliveryFee.toInt()}',
                  valueColor: order.deliveryFee == 0 ? AppTheme.success : null),
              const Divider(height: 16),
              _SummaryRow('Total', '₹${order.total.toInt()}', bold: true),
            ]),

            const SizedBox(height: 20),
          ],
        ),
      ),

      bottomNavigationBar: order.status != OrderStatus.delivered &&
              order.status != OrderStatus.cancelled
          ? Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () => _nextStatus(context, order),
                    child: Text(_nextButtonLabel(order.status)),
                  ),
                  if (order.status == OrderStatus.preparing) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Print Delivery Label',
                          style: TextStyle(color: AppTheme.primary)),
                    ),
                  ],
                ],
              ),
            )
          : null,
    );
  }

  String _nextButtonLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:   return '✓ Accept Order';
      case OrderStatus.accepted:  return '▶ Start Preparing';
      case OrderStatus.preparing: return '✓ Mark Ready for Pickup';
      default: return '';
    }
  }

  OrderStatus _nextStatusValue(OrderStatus current) {
    switch (current) {
      case OrderStatus.pending:   return OrderStatus.accepted;
      case OrderStatus.accepted:  return OrderStatus.preparing;
      case OrderStatus.preparing: return OrderStatus.delivered;
      default: return current;
    }
  }

  void _nextStatus(BuildContext context, ShopOrder order) {
    context.read<AppProvider>().updateOrderStatus(
        order.id, _nextStatusValue(order.status));
    Navigator.pop(context);
  }
}

class _StepDot extends StatelessWidget {
  final String label;
  final bool done;
  final bool active;
  final bool isHourglass;

  const _StepDot({
    required this.label,
    this.done = false,
    this.active = false,
    this.isHourglass = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: done
                ? AppTheme.primary
                : active
                    ? Colors.white : Colors.grey.shade100,
            shape: BoxShape.circle,
            border: Border.all(
              color: done || active ? AppTheme.primary : Colors.grey.shade300,
              width: done ? 0 : 2,
            ),
          ),
          child: Center(
            child: done
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : isHourglass
                    ? const Text('⏳', style: TextStyle(fontSize: 14))
                    : null,
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                fontSize: 10,
                color: done || active ? AppTheme.primary : Colors.grey,
                fontWeight: done || active
                    ? FontWeight.w600 : FontWeight.normal)),
      ],
    );
  }
}

class _StepLine extends StatelessWidget {
  final bool done;
  const _StepLine({this.done = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 18),
        color: done ? AppTheme.primary : Colors.grey.shade200,
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  const _SummaryRow(this.label, this.value,
      {this.bold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: bold ? AppTheme.textDark : AppTheme.textGrey,
                fontWeight: bold ? FontWeight.w700 : FontWeight.normal)),
        Text(value,
            style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                fontSize: bold ? 17 : 14,
                color: valueColor ?? AppTheme.textDark)),
      ],
    );
  }
}
