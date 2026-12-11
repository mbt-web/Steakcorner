import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models/menu_item.dart';
import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/asset_image.dart';
import '../widgets/cart_bar.dart';
import '../widgets/dish_tile.dart';
import 'order_tracking_screen.dart';
import 'scan_table_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final active = state.activeOrder;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
              children: [
                const _TopBar(),
                const SizedBox(height: 14),
                if (active != null) ...[_ActiveOrderBanner(order: active), const SizedBox(height: 14)],
                const _Hero(),
                const SizedBox(height: 12),
                const _InfoRow(),
                const SizedBox(height: 12),
                const _DineInCard(),
                const SizedBox(height: 22),
                _SectionHeader(title: 'Bestsellers', action: 'See menu', onTap: () => state.openMenu()),
                const SizedBox(height: 10),
                SizedBox(
                  height: 196,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.repo.popular.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => DishCard(item: state.repo.popular[i]),
                  ),
                ),
                const SizedBox(height: 22),
                const _RewardsStrip(),
                const SizedBox(height: 22),
                _SectionHeader(
                  title: 'Barkada & student deals',
                  action: 'Bundles',
                  onTap: () => state.openMenu(MenuCategory.bundles),
                ),
                const SizedBox(height: 10),
                for (final b in state.repo.byCategory(MenuCategory.bundles)) ...[
                  DishTile(item: b),
                  const SizedBox(height: 10),
                ],
              ],
            ),
            const Positioned(left: 0, right: 0, bottom: 0, child: CartBar()),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.green, width: 2),
          ),
          child: const ClipOval(child: SafeAssetImage('assets/brand/logo.png', fit: BoxFit.contain)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.table != null ? 'DINING IN · TABLE ${state.table}' : 'DELIVERING TO',
                style: const TextStyle(color: AppColors.red, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
              const Row(
                children: [
                  Flexible(
                    child: Text(DemoData.storeBranch,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w800, fontSize: 15)),
                  ),
                  Icon(Icons.keyboard_arrow_down, color: AppColors.green, size: 18),
                ],
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: AppColors.yellow,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
                side: BorderSide(color: AppColors.green, width: 1.5),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => state.setTab(2),
                child: const SizedBox(width: 44, height: 44, child: Icon(Icons.outdoor_grill, color: AppColors.green)),
              ),
            ),
            if (state.cartCount > 0)
              Positioned(
                right: -5,
                top: -5,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: AppColors.red,
                  child: Text('${state.cartCount}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.green, width: 2),
        boxShadow: const [BoxShadow(color: AppColors.green, offset: Offset(4, 4))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SafeAssetImage('assets/brand/storefront.jpg', width: double.infinity, height: 150),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Real Steaks.\nEveryday Prices.', style: AppTheme.headline),
                const SizedBox(height: 6),
                const Text('Fresh. Flame-grilled. Made for you.', style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.yellow,
                      foregroundColor: AppColors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: const BorderSide(color: AppColors.green, width: 1.5),
                      ),
                    ),
                    onPressed: () => state.openMenu(),
                    child: const Text('Order Now', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(18)),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('OPEN TODAY',
                    style: TextStyle(color: AppColors.sage, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
                SizedBox(height: 4),
                Text('10AM – 10PM', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.green, width: 1.5),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.local_fire_department, color: AppColors.red, size: 18),
                    SizedBox(width: 4),
                    Text('Live Grill', style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w900)),
                  ],
                ),
                SizedBox(height: 4),
                Text('Sizzle in 90 sec, served in 6 min',
                    style: TextStyle(color: AppColors.green, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// GetPayGo dine-in card: scan the table QR, order and pay on the spot.
class _DineInCard extends StatelessWidget {
  const _DineInCard();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final table = state.table;
    return Material(
      color: GpgColors.night,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          if (table == null) {
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ScanTableScreen()));
          } else {
            state.openMenu();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: GpgColors.gold, borderRadius: BorderRadius.circular(14)),
                child: Icon(table == null ? Icons.qr_code_scanner : Icons.table_restaurant, color: GpgColors.night, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      table == null ? 'Dining in? Scan your table' : 'Table $table · order from your phone',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.5),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      table == null
                          ? 'Order and pay on the spot with GetPayGo. No cashier line.'
                          : 'Pay with GetPayGo when you are ready. Staff see it instantly.',
                      style: const TextStyle(color: GpgColors.goldLight, fontSize: 12.5, height: 1.3),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: GpgColors.gold),
            ],
          ),
        ),
      ),
    );
  }
}

class _RewardsStrip extends StatelessWidget {
  const _RewardsStrip();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.yellow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.green, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Steak Stamps', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.green, fontSize: 16)),
              const Spacer(),
              Text('${state.steakStamps}/${AppState.stampsForReward}',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.green)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < AppState.stampsForReward; i++)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    height: 34,
                    decoration: BoxDecoration(
                      color: i < state.steakStamps ? AppColors.green : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.green, width: 1.5),
                    ),
                    child: Icon(
                      i == AppState.stampsForReward - 1 ? Icons.card_giftcard : Icons.local_fire_department,
                      size: 16,
                      color: i < state.steakStamps ? AppColors.yellow : AppColors.sage,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Every steak earns a stamp. Your 6th steak is 50% off.',
              style: TextStyle(color: AppColors.green, fontSize: 12.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ActiveOrderBanner extends StatelessWidget {
  const _ActiveOrderBanner({required this.order});

  final Order order;

  String get _status {
    switch (order.stage) {
      case OrderStage.placed:
        return 'Order received';
      case OrderStage.grilling:
        return 'On the grill';
      case OrderStage.ready:
        return order.type == FulfilmentType.delivery ? 'Packed, booking rider' : 'Ready';
      case OrderStage.riderBooked:
        return 'Rider picking up';
      case OrderStage.onTheWay:
        return 'On the way to you';
      case OrderStage.completed:
        return 'Completed';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.red,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => OrderTrackingScreen(orderId: order.id))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.local_fire_department, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Order ${order.id} · $_status',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
              const Text('Track', style: TextStyle(color: AppColors.yellow, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.action, required this.onTap});

  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppTheme.sectionTitle)),
        TextButton(
          onPressed: onTap,
          child: Text(action, style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
