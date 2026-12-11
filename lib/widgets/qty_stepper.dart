import 'package:flutter/material.dart';

/// Pill with − qty + used on dish tiles and in the cart.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
    required this.color,
    required this.onColor,
    this.compact = false,
  });

  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final Color color;
  final Color onColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 28.0 : 32.0;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _RoundButton(icon: Icons.remove, size: size, onTap: onRemove, color: onColor, iconColor: color),
          SizedBox(
            width: compact ? 26 : 30,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              style: TextStyle(color: onColor, fontWeight: FontWeight.w800, fontSize: compact ? 13 : 14),
            ),
          ),
          _RoundButton(icon: Icons.add, size: size, onTap: onAdd, color: onColor, iconColor: color),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.size, required this.onTap, required this.color, required this.iconColor});

  final IconData icon;
  final double size;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: size, height: size, child: Icon(icon, size: size * 0.55, color: iconColor)),
      ),
    );
  }
}
