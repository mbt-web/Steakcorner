import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';

/// Live order status. In this demo the progress moves every 3 seconds.
class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, required this.orderId, this.justPlaced = false});

  final String orderId;
  final bool justPlaced;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final order = state.orderById(orderId);
    if (order == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Order not found')));
    }
    final s = order.stage.index;

    final steps = <Widget>[];
    switch (order.type) {
      case FulfilmentType.delivery:
        steps.addAll([
          _Step(
            done: s >= OrderStage.ready.index,
            active: s == OrderStage.grilling.index,
            title: 'On the grill',
            subtitle: 'Seared to your doneness',
          ),
          _Step(
            done: s >= OrderStage.riderBooked.index,
            active: s == OrderStage.ready.index,
            title: 'Packed, booking rider',
            subtitle: 'Staff pack your bag and book Lalamove',
          ),
          _Step(
            done: s >= OrderStage.onTheWay.index,
            active: s == OrderStage.riderBooked.index,
            title: 'Rider picked up',
            subtitle: order.rider == null ? 'Waiting for rider' : '${order.rider!.provider} • ${order.rider!.name}',
            child: order.rider == null ? null : _RiderCard(rider: order.rider!),
          ),
          _Step(
            done: s == OrderStage.completed.index,
            active: s == OrderStage.onTheWay.index,
            title: 'Delivered',
            subtitle: order.address,
            last: true,
          ),
        ]);
        break;
      case FulfilmentType.pickup:
        steps.addAll([
          _Step(
            done: s >= OrderStage.ready.index,
            active: s == OrderStage.grilling.index,
            title: 'On the grill',
            subtitle: 'Seared to your doneness',
          ),
          _Step(
            done: s == OrderStage.completed.index,
            active: s == OrderStage.ready.index,
            title: 'Ready for pickup',
            subtitle: '${DemoData.storeName} counter, ${DemoData.storeBranch}',
            last: true,
          ),
        ]);
        break;
      case FulfilmentType.dineIn:
        steps.addAll([
          _Step(
            done: s >= OrderStage.ready.index,
            active: s == OrderStage.grilling.index,
            title: 'On the grill',
            subtitle: 'Watch the grill theater while you wait',
          ),
          _Step(
            done: s == OrderStage.completed.index,
            active: s == OrderStage.ready.index,
            title: 'Served to Table ${order.table ?? '-'}',
            subtitle: 'Already paid, no need to go to the cashier',
            last: true,
          ),
        ]);
        break;
    }

    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.id}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _StatusHeader(order: order),
          const SizedBox(height: 16),
          _Step(
            done: true,
            active: order.stage == OrderStage.placed,
            title: order.payment == PaymentMethod.cod ? 'Order placed' : 'Paid & order placed',
            subtitle: order.payment == PaymentMethod.cod
                ? 'Cash on delivery • ${order.itemCount} items'
                : 'Paid with ${order.payment.label}${order.paymentRef != null ? ' • ${order.paymentRef}' : ''}',
          ),
          ...steps,
          const SizedBox(height: 8),
          _Totals(order: order),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.green,
                side: const BorderSide(color: AppColors.green, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: const Text('Back to home', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.order});

  final Order order;

  String get _headline => switch (order.stage) {
        OrderStage.placed => 'Order received!',
        OrderStage.grilling => 'Your steak is on the grill',
        OrderStage.ready => switch (order.type) {
            FulfilmentType.delivery => 'Packed, booking your rider',
            FulfilmentType.pickup => 'Ready for pickup',
            FulfilmentType.dineIn => 'Coming to your table',
          },
        OrderStage.riderBooked => 'Rider is picking up your bag',
        OrderStage.onTheWay => 'On the way to you',
        OrderStage.completed => switch (order.type) {
            FulfilmentType.delivery => 'Delivered. Enjoy!',
            FulfilmentType.pickup => 'Picked up. Enjoy!',
            FulfilmentType.dineIn => 'Served. Enjoy your steak!',
          },
      };

  @override
  Widget build(BuildContext context) {
    final total = order.type == FulfilmentType.delivery ? OrderStage.values.length : 4;
    final pos = order.stage == OrderStage.completed ? total : order.stage.index + 1;
    final done = order.stage == OrderStage.completed;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.yellow,
                child: Icon(done ? Icons.check : Icons.local_fire_department, color: AppColors.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(_headline, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: pos / total,
              minHeight: 8,
              backgroundColor: AppColors.greenSoft,
              color: AppColors.yellow,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            done
                ? '+${order.pointsEarned} points${order.stampsEarned > 0 ? ' and +${order.stampsEarned} Steak Stamps' : ''} added'
                : 'Demo: status moves forward every few seconds',
            style: const TextStyle(color: AppColors.sage, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.done,
    required this.active,
    required this.title,
    required this.subtitle,
    this.child,
    this.last = false,
  });

  final bool done;
  final bool active;
  final String title;
  final String subtitle;
  final Widget? child;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.success : (active ? AppColors.green : const Color(0xFFC9C5BC));
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: done ? AppColors.success : (active ? AppColors.yellow : Colors.white),
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: done
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : active
                          ? const Padding(
                              padding: EdgeInsets.all(4),
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.green),
                            )
                          : null,
                ),
                if (!last)
                  Expanded(child: Container(width: 2, color: done ? AppColors.success : const Color(0xFFDDD8CE))),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: done || active ? AppColors.green : AppColors.muted,
                      )),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                  if (child != null) ...[const SizedBox(height: 8), child!],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RiderCard extends StatelessWidget {
  const _RiderCard({required this.rider});

  final RiderInfo rider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFFFF6600),
            child: Icon(Icons.two_wheeler, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rider.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text('${rider.provider} • Motorcycle • ${rider.plate}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.call, color: AppColors.success),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Demo: would call ${rider.name} at ${rider.phone}')),
            ),
          ),
        ],
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    Widget row(String a, String b, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Expanded(child: Text(a, style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w500))),
              Text(b, style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w600)),
            ],
          ),
        );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          for (final l in order.lines)
            row('${l.qty} × ${l.item.name}${l.doneness != null ? ' (${l.doneness})' : ''}', peso(l.total)),
          const Divider(height: 16),
          row('Subtotal', peso(order.subtotal)),
          if (order.type == FulfilmentType.delivery)
            row('Delivery', order.deliveryFee == 0 ? 'Free' : peso(order.deliveryFee)),
          if (order.discount > 0) row('First-order voucher', '-${peso(order.discount)}'),
          row(order.payment == PaymentMethod.cod ? 'Total to pay' : 'Total paid', peso(order.total), bold: true),
        ],
      ),
    );
  }
}
