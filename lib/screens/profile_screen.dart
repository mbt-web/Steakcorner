import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/asset_image.dart';
import 'order_tracking_screen.dart';
import 'scan_table_screen.dart';

/// "You": rewards, Steak Stamps, GetPayGo wallet, orders and the store.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('You', style: AppTheme.sectionTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Member card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(22)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.yellow,
                      child: Text('JD', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w900)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(state.customerName,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                          Text(state.phone, style: const TextStyle(color: AppColors.sage)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${state.points}',
                            style: const TextStyle(color: AppColors.yellow, fontWeight: FontWeight.w900, fontSize: 24)),
                        const Text('points', style: TextStyle(color: AppColors.sage, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: state.rewardProgress,
                    minHeight: 8,
                    backgroundColor: AppColors.greenSoft,
                    color: AppColors.yellow,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${AppState.pointsPerReward - state.points % AppState.pointsPerReward} points to a free side'
                  '${state.rewardsAvailable > 0 ? ' • ${state.rewardsAvailable} reward ready' : ''}',
                  style: const TextStyle(color: AppColors.sage, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Steak Stamps
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.green, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Steak Stamps ${state.steakStamps}/${AppState.stampsForReward}',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.green, fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  state.steakStamps >= AppState.stampsForReward
                      ? 'Your next steak is 50% off!'
                      : '${AppState.stampsForReward - state.steakStamps} more steak${AppState.stampsForReward - state.steakStamps == 1 ? '' : 's'} to 50% off',
                  style: const TextStyle(color: AppColors.green),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // GetPayGo wallet
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: GpgColors.night, borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: GpgColors.gold, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.account_balance_wallet, color: GpgColors.night),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('GetPayGo wallet',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                      Text('Balance ${peso(state.gpgBalance)} • GCash, Maya and card linked',
                          style: const TextStyle(color: GpgColors.goldLight, fontSize: 12.5)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const ScanTableScreen())),
                  child: const Text('Scan', style: TextStyle(color: GpgColors.gold, fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ),
          if (state.table != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.table_restaurant, size: 18, color: AppColors.green),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Dining in at Table ${state.table}',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.green)),
                ),
                TextButton(onPressed: () => state.setTable(null), child: const Text('Leave table')),
              ],
            ),
          ],
          const SizedBox(height: 12),
          // Referral
          _Tile(
            icon: Icons.card_giftcard,
            title: 'Invite friends: ${state.referralCode}',
            subtitle: 'They get ₱100 off, you get ₱100 after their first order',
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Demo: code ${state.referralCode} copied')),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Your orders', style: AppTheme.sectionTitle),
          const SizedBox(height: 8),
          if (state.orders.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No orders yet. Your first order gets ₱50 off.', style: TextStyle(color: AppColors.muted)),
            )
          else
            for (final o in state.orders)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _Tile(
                  icon: o.type == FulfilmentType.delivery
                      ? Icons.delivery_dining
                      : (o.type == FulfilmentType.pickup ? Icons.storefront : Icons.table_restaurant),
                  title: '${o.id} • ${peso(o.total)}',
                  subtitle:
                      '${o.type.label}${o.table != null ? ' · Table ${o.table}' : ''} • ${o.itemCount} items • ${o.payment.label} • ${o.isActive ? 'In progress' : 'Completed'}',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => OrderTrackingScreen(orderId: o.id))),
                ),
              ),
          const SizedBox(height: 20),
          const Text('Our store', style: AppTheme.sectionTitle),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.green, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SafeAssetImage('assets/brand/dining.jpg', width: double.infinity, height: 140),
                Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${DemoData.storeName} · ${DemoData.storeBranch}',
                          style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.green)),
                      SizedBox(height: 2),
                      Text(DemoData.storeAddress, style: TextStyle(color: AppColors.muted)),
                      Text(DemoData.storeHours, style: TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Demo build • sample menu and prices',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: AppColors.green, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.green)),
                    Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
