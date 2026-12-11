import 'package:flutter/material.dart';

import '../models/cart_line.dart';
import '../models/menu_item.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import 'asset_image.dart';
import 'dish_sheet.dart';
import 'qty_stepper.dart';

/// Menu row: photo, name, price and an add button (or stepper).
class DishTile extends StatelessWidget {
  const DishTile({super.key, required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final qty = state.qtyOfItem(item.id);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => showDishSheet(context, item),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.green, width: 1.6),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SafeAssetImage(item.image, width: 92, height: 92),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(item.name,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: AppColors.green)),
                        ),
                        if (item.popular)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.yellow,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.green),
                            ),
                            child: const Text('POPULAR',
                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: AppColors.green)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.25)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(999)),
                          child: Text(peso(item.price),
                              style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.green, fontSize: 13)),
                        ),
                        const Spacer(),
                        if (qty > 0 && !item.hasDoneness)
                          QtyStepper(
                            qty: qty,
                            compact: true,
                            color: AppColors.green,
                            onColor: Colors.white,
                            onAdd: () => state.add(item),
                            onRemove: () => state.removeOne(CartLine.keyFor(item, null)),
                          )
                        else
                          _AddButton(
                            badge: qty,
                            onTap: () => item.hasDoneness ? showDishSheet(context, item) : state.add(item),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap, required this.badge});

  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: AppColors.green,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: const SizedBox(width: 36, height: 36, child: Icon(Icons.add, color: Colors.white, size: 20)),
          ),
        ),
        if (badge > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.red,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text('$badge', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white)),
            ),
          ),
      ],
    );
  }
}

/// Compact card used in horizontal "Popular" lists on Home.
class DishCard extends StatelessWidget {
  const DishCard({super.key, required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => showDishSheet(context, item),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.green, width: 1.6),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SafeAssetImage(item.image, width: double.infinity, height: 104),
                ),
                const SizedBox(height: 8),
                Text(item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.green)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(peso(item.price), style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.red)),
                    const Spacer(),
                    const CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.green,
                      child: Icon(Icons.add, size: 16, color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
