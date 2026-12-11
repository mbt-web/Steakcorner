import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_colors.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'menu_screen.dart';
import 'profile_screen.dart';

/// Bottom navigation: Home, Menu, Your Grill (cart), You.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: IndexedStack(
        index: state.tab,
        children: const [HomeScreen(), MenuScreen(), CartScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: _BottomNav(index: state.tab, cartCount: state.cartCount, onTap: state.setTab),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.cartCount, required this.onTap});

  final int index;
  final int cartCount;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.restaurant_menu_outlined, Icons.restaurant_menu, 'Menu'),
    (Icons.outdoor_grill_outlined, Icons.outdoor_grill, 'Your Grill'),
    (Icons.person_outline, Icons.person, 'You'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 48,
                              height: 34,
                              decoration: BoxDecoration(
                                color: index == i ? AppColors.yellow : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: index == i ? AppColors.green : Colors.transparent, width: 1.5),
                              ),
                              child: Icon(index == i ? _items[i].$2 : _items[i].$1,
                                  size: 21, color: index == i ? AppColors.green : const Color(0xFF9A9A9A)),
                            ),
                            if (i == 2 && cartCount > 0)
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
                                  child: Text('$cartCount',
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white)),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _items[i].$3,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: index == i ? FontWeight.w800 : FontWeight.w500,
                            color: index == i ? AppColors.green : const Color(0xFF9A9A9A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
