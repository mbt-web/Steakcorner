import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import 'getpaygo_pay_screen.dart';
import 'order_tracking_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late FulfilmentType _type;
  PaymentMethod _payment = PaymentMethod.getpaygo;
  int _table = 4;
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    _type = state.table != null ? FulfilmentType.dineIn : FulfilmentType.delivery;
    _table = state.table ?? 4;
  }

  Future<void> _editAddress(AppState state) async {
    final controller = TextEditingController(text: state.address);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delivery address'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Unit, street, barangay, city'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('Save')),
        ],
      ),
    );
    if (result != null) state.updateAddress(result);
  }

  Future<void> _pay(AppState state) async {
    final total = state.totalFor(_type);
    String? ref;
    if (_payment == PaymentMethod.getpaygo) {
      // Opens the GetPayGo payment sheet; returns the reference when paid.
      ref = await Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          fullscreenDialog: true,
          builder: (_) => GetPayGoPayScreen(
            amount: total,
            label: _type == FulfilmentType.dineIn
                ? 'Table $_table · Dine in'
                : (_type == FulfilmentType.pickup ? 'Pickup order' : 'Delivery order'),
          ),
        ),
      );
      if (ref == null || !mounted) return;
    } else {
      setState(() => _placing = true);
      // Demo only: stands in for the PayMongo / e-wallet confirmation.
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
    }
    final order = state.placeOrder(
      payment: _payment,
      type: _type,
      table: _type == FulfilmentType.dineIn ? _table : null,
      paymentRef: ref,
    );
    state.setTab(0);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => OrderTrackingScreen(orderId: order.id, justPlaced: true)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final fee = state.deliveryFeeFor(_type);
    final total = state.totalFor(_type);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
            children: [
              _ToggleRow(
                value: _type,
                onChanged: (v) => setState(() {
                  _type = v;
                  if (v != FulfilmentType.delivery && _payment == PaymentMethod.cod) _payment = PaymentMethod.getpaygo;
                }),
              ),
              const SizedBox(height: 14),
              if (_type == FulfilmentType.delivery)
                _Card(
                  title: 'Deliver to',
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: AppColors.red),
                      const SizedBox(width: 10),
                      Expanded(child: Text(state.address, style: const TextStyle(height: 1.3))),
                      TextButton(onPressed: () => _editAddress(state), child: const Text('Edit')),
                    ],
                  ),
                )
              else if (_type == FulfilmentType.pickup)
                const _Card(
                  title: 'Pick up at',
                  child: Row(
                    children: [
                      Icon(Icons.storefront, color: AppColors.green),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text('${DemoData.storeName}, ${DemoData.storeBranch}\nReady in about 15–20 min',
                            style: TextStyle(height: 1.3)),
                      ),
                    ],
                  ),
                )
              else
                _Card(
                  title: 'Your table',
                  child: Row(
                    children: [
                      const Icon(Icons.table_restaurant, color: AppColors.green),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.table != null ? 'Table $_table (scanned)' : 'Table $_table',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ),
                      DropdownButton<int>(
                        value: _table,
                        underline: const SizedBox.shrink(),
                        items: [
                          for (var t = 1; t <= 20; t++) DropdownMenuItem<int>(value: t, child: Text('Table $t')),
                        ],
                        onChanged: (v) => setState(() => _table = v ?? _table),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              _Card(
                title: 'When',
                child: Row(
                  children: [
                    const Icon(Icons.schedule, color: AppColors.green),
                    const SizedBox(width: 10),
                    Text(_type == FulfilmentType.dineIn
                        ? 'Straight to the grill • about 6 min'
                        : (_type == FulfilmentType.pickup ? 'As soon as possible • 15–20 min' : 'As soon as possible • 25–35 min')),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Card(
                title: 'Payment',
                child: Column(
                  children: [
                    for (final m in PaymentMethod.values)
                      if (!(m == PaymentMethod.cod && _type != FulfilmentType.delivery))
                        _PaymentTile(
                          method: m,
                          selected: _payment == m,
                          balance: m == PaymentMethod.getpaygo ? state.gpgBalance : null,
                          onTap: () => setState(() => _payment = m),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Card(
                title: 'Order summary',
                child: Column(
                  children: [
                    for (final l in state.cartLines)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${l.qty} × ${l.item.name}${l.doneness != null ? ' (${l.doneness})' : ''}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Text(peso(l.total)),
                          ],
                        ),
                      ),
                    const Divider(height: 18),
                    _line('Subtotal', peso(state.subtotal)),
                    if (_type == FulfilmentType.delivery) _line('Delivery (Lalamove)', fee == 0 ? 'Free' : peso(fee)),
                    if (state.discount > 0) _line('First-order voucher', '-${peso(state.discount)}', color: AppColors.success),
                    const SizedBox(height: 4),
                    _line('Total', peso(total), bold: true),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'You earn ${state.subtotal ~/ 10} points'
                '${state.steaksInCart > 0 ? ' and ${state.steaksInCart} Steak Stamp${state.steaksInCart == 1 ? '' : 's'}' : ''} with this order.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: AppColors.bg,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: SizedBox(
                    height: 56,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _payment == PaymentMethod.getpaygo ? GpgColors.night : AppColors.green,
                        disabledBackgroundColor: AppColors.muted,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      ),
                      onPressed: _placing || state.cartIsEmpty ? null : () => _pay(state),
                      child: _placing
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                    width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                                SizedBox(width: 12),
                                Text('Confirming payment…', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
                              ],
                            )
                          : Text(
                              _payment == PaymentMethod.cod
                                  ? 'Place order • ${peso(total)}'
                                  : 'Pay ${peso(total)} with ${_payment == PaymentMethod.card ? 'card' : _payment.label}',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                color: _payment == PaymentMethod.getpaygo ? GpgColors.gold : Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String a, String b, {bool bold = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Text(a, style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w500, fontSize: bold ? 17 : 14)),
            const Spacer(),
            Text(b, style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w600, fontSize: bold ? 17 : 14, color: color)),
          ],
        ),
      );
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({required this.value, required this.onChanged});

  final FulfilmentType value;
  final ValueChanged<FulfilmentType> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(FulfilmentType t, IconData icon) {
      final sel = value == t;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(t),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: sel ? AppColors.green : Colors.transparent, borderRadius: BorderRadius.circular(14)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: sel ? AppColors.yellow : AppColors.green),
                const SizedBox(width: 6),
                Text(t.label, style: TextStyle(fontWeight: FontWeight.w800, color: sel ? Colors.white : AppColors.green)),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.green, width: 1.5),
      ),
      child: Row(
        children: [
          seg(FulfilmentType.delivery, Icons.delivery_dining),
          seg(FulfilmentType.pickup, Icons.storefront),
          seg(FulfilmentType.dineIn, Icons.table_restaurant),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: AppColors.muted)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.method, required this.selected, required this.onTap, this.balance});

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;
  final int? balance;

  IconData get _icon {
    switch (method) {
      case PaymentMethod.getpaygo:
        return Icons.qr_code_scanner;
      case PaymentMethod.gcash:
      case PaymentMethod.maya:
        return Icons.account_balance_wallet_outlined;
      case PaymentMethod.card:
        return Icons.credit_card;
      case PaymentMethod.cod:
        return Icons.payments_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gpg = method == PaymentMethod.getpaygo;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: gpg ? GpgColors.night : AppColors.card,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_icon, size: 20, color: gpg ? GpgColors.gold : AppColors.green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(method.label, style: const TextStyle(fontWeight: FontWeight.w800)),
                      if (gpg) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(color: GpgColors.gold, borderRadius: BorderRadius.circular(6)),
                          child: const Text('PAY ON THE SPOT',
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: GpgColors.night)),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    balance != null ? '${method.hint} • Wallet ${peso(balance!)}' : method.hint,
                    style: const TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected ? AppColors.green : const Color(0xFFBDBDBD)),
          ],
        ),
      ),
    );
  }
}
