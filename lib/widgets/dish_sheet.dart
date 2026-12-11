import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import 'asset_image.dart';
import 'qty_stepper.dart';

Future<void> showDishSheet(BuildContext context, MenuItem item) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _DishSheet(item: item),
  );
}

class _DishSheet extends StatefulWidget {
  const _DishSheet({required this.item});

  final MenuItem item;

  @override
  State<_DishSheet> createState() => _DishSheetState();
}

class _DishSheetState extends State<_DishSheet> {
  int _qty = 1;
  String _doneness = 'Medium rare';

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final state = AppScope.read(context);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              child: Stack(
                children: [
                  SafeAssetImage(item.image, width: double.infinity, height: 220),
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.pop(context),
                        child: const Padding(padding: EdgeInsets.all(6), child: Icon(Icons.close, size: 20)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.name,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.green)),
                      ),
                      Text(peso(item.price),
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.red)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(item.description, style: const TextStyle(color: AppColors.muted, height: 1.35)),
                  if (item.calories != null) ...[
                    const SizedBox(height: 4),
                    Text('${item.calories} kcal',
                        style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700)),
                  ],
                  if (item.hasDoneness) ...[
                    const SizedBox(height: 16),
                    const Text('HOW DO YOU WANT IT?',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: AppColors.muted)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final d in kDoneness)
                          ChoiceChip(
                            label: Text(d),
                            selected: _doneness == d,
                            onSelected: (_) => setState(() => _doneness = d),
                            selectedColor: AppColors.green,
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: _doneness == d ? Colors.white : AppColors.green,
                            ),
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.green),
                            showCheckmark: false,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      QtyStepper(
                        qty: _qty,
                        color: AppColors.card,
                        onColor: AppColors.green,
                        onAdd: () => setState(() => _qty++),
                        onRemove: () => setState(() => _qty = _qty > 1 ? _qty - 1 : 1),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.yellow,
                              foregroundColor: AppColors.green,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            ),
                            onPressed: () {
                              final messenger = ScaffoldMessenger.of(context);
                              state.add(item, doneness: item.hasDoneness ? _doneness : null, qty: _qty);
                              Navigator.pop(context);
                              messenger.showSnackBar(
                                SnackBar(
                                  duration: const Duration(milliseconds: 1400),
                                  content: Text('Added ${item.name} to your grill'),
                                ),
                              );
                            },
                            child: Text('Add to grill • ${peso(item.price * _qty)}',
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
