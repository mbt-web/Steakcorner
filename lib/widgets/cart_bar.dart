import 'package:flutter/material.dart';

import '../screens/cart_screen.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';

/// Floating "N items • ₱X  View grill" bar shown while the cart has items.
class CartBar extends StatelessWidget {
  const CartBar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (state.cartIsEmpty) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Material(
          color: AppColors.green,
          borderRadius: BorderRadius.circular(20),
          elevation: 8,
          shadowColor: fade(Colors.black, 0.3),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const CartScreen(standalone: true)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: AppColors.yellow, shape: BoxShape.circle),
                    child: Text('${state.cartCount}',
                        style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${state.cartCount} item${state.cartCount == 1 ? '' : 's'} • ${peso(state.subtotal)}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.table != null ? 'Table ${state.table} • pay on the spot' : 'Delivery, pickup or dine in',
                          style: TextStyle(color: fade(Colors.white, 0.7), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(999)),
                    child: const Text('Your Grill', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
