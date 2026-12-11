import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/asset_image.dart';
import '../widgets/qty_stepper.dart';
import 'checkout_screen.dart';

/// "Your Grill": the cart.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.standalone = false});

  /// True when pushed from the cart bar (shows a back button).
  final bool standalone;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: standalone,
        title: const Text('Your Grill', style: AppTheme.sectionTitle),
        actions: [
          if (!state.cartIsEmpty)
            TextButton(
              onPressed: state.clearCart,
              child: const Text('Clear', style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w800)),
            ),
        ],
      ),
      body: state.cartIsEmpty ? _Empty(standalone: standalone) : _Filled(state: state),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.standalone});

  final bool standalone;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.outdoor_grill, size: 72, color: AppColors.sage),
            const SizedBox(height: 12),
            const Text('Your grill is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.green)),
            const SizedBox(height: 6),
            const Text('Add some sizzle from the menu board.', style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.yellow, foregroundColor: AppColors.green),
              onPressed: () {
                if (standalone) Navigator.of(context).pop();
                state.openMenu();
              },
              child: const Text('Start order', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Filled extends StatelessWidget {
  const _Filled({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
          children: [
            for (final line in state.cartLines)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.green, width: 1.5),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SafeAssetImage(line.item.image, width: 60, height: 60),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(line.item.name,
                              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.green)),
                          if (line.doneness != null)
                            Text(line.doneness!, style: const TextStyle(color: AppColors.red, fontSize: 12, fontWeight: FontWeight.w700)),
                          Text(peso(line.total), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                        ],
                      ),
                    ),
                    QtyStepper(
                      qty: line.qty,
                      compact: true,
                      color: AppColors.yellow,
                      onColor: AppColors.green,
                      onAdd: () => state.addOne(line.key),
                      onRemove: () => state.removeOne(line.key),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  _row('Subtotal', peso(state.subtotal)),
                  if (state.discount > 0)
                    _row('First-order voucher', '-${peso(state.discount)}', color: AppColors.success),
                  if (state.steaksInCart > 0)
                    _row('Steak Stamps earned', '+${state.steaksInCart}', color: AppColors.red),
                  const SizedBox(height: 4),
                  const Text('Delivery fee or table is chosen at checkout.',
                      style: TextStyle(color: AppColors.muted, fontSize: 12)),
                ],
              ),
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
                      backgroundColor: AppColors.yellow,
                      foregroundColor: AppColors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: const BorderSide(color: AppColors.green, width: 1.5),
                      ),
                    ),
                    onPressed: () => Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => const CheckoutScreen())),
                    child: Text('Checkout • ${peso(state.subtotal - state.discount)}',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(String a, String b, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Text(a, style: const TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(b, style: TextStyle(fontWeight: FontWeight.w800, color: color ?? AppColors.green)),
          ],
        ),
      );
}
