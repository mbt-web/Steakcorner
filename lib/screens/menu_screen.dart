import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/cart_bar.dart';
import '../widgets/dish_tile.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = state.repo.byCategory(state.menuCategory);
    return Scaffold(
      appBar: AppBar(
        title: const Text('The Menu Board'),
        actions: [
          if (state.table != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                avatar: const Icon(Icons.table_restaurant, size: 16, color: GpgColors.night),
                label: Text('Table ${state.table}', style: const TextStyle(fontWeight: FontWeight.w800)),
                backgroundColor: GpgColors.goldLight,
                side: BorderSide.none,
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _Chip(label: 'All', selected: state.menuCategory == null, onTap: () => state.setMenuCategory(null)),
                    for (final c in MenuCategory.values)
                      _Chip(label: c.label, selected: state.menuCategory == c, onTap: () => state.setMenuCategory(c)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => DishTile(item: items[i]),
                ),
              ),
            ],
          ),
          const Positioned(left: 0, right: 0, bottom: 0, child: CartBar()),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.green : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.green, width: 1.5),
          ),
          child: Text(label,
              style: TextStyle(fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.green)),
        ),
      ),
    );
  }
}
