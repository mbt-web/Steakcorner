import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/qr_code.dart';

/// Simulated camera view that "scans" the GetPayGo QR on a table tent.
/// In the real app this uses the phone camera; here it finds Table 4
/// after two seconds.
class ScanTableScreen extends StatefulWidget {
  const ScanTableScreen({super.key});

  @override
  State<ScanTableScreen> createState() => _ScanTableScreenState();
}

class _ScanTableScreenState extends State<ScanTableScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _line =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat(reverse: true);
  bool _found = false;
  static const int _table = 4;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      _line.stop();
      setState(() => _found = true);
    });
  }

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  void _start() {
    final state = AppScope.read(context);
    state.setTable(_table);
    state.openMenu();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C130D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Scan table QR', style: TextStyle(color: Colors.white)),
      ),
      body: Stack(
        children: [
          // Table top
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 280,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF8A5A3B), Color(0xFF6B4429)],
                ),
              ),
            ),
          ),
          const Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: Text('Point your camera at the QR on your table',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
          Align(
            alignment: const Alignment(0, -0.25),
            child: SizedBox(
              width: 270,
              height: 310,
              child: Stack(
                children: [
                  // Table tent
                  Center(
                    child: Container(
                      width: 220,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Steak Corner',
                              style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w900, fontSize: 18)),
                          SizedBox(height: 6),
                          DemoQr(size: 160, seed: 7),
                          SizedBox(height: 6),
                          Text('TABLE 4 · SCAN TO ORDER & PAY',
                              style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w900, fontSize: 11)),
                          SizedBox(height: 2),
                          Text('Powered by GetPayGo',
                              style: TextStyle(color: GpgColors.goldDeep, fontWeight: FontWeight.w700, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
                  // Viewfinder corners
                  for (final a in const [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight])
                    Align(alignment: a, child: _Corner(alignment: a, found: _found)),
                  // Scan line
                  if (!_found)
                    Positioned(
                      left: 14,
                      right: 14,
                      top: 14,
                      bottom: 14,
                      child: AnimatedBuilder(
                        animation: _line,
                        builder: (_, __) => Align(
                          alignment: Alignment(0, _line.value * 2 - 1),
                          child: Container(
                            height: 3,
                            decoration: const BoxDecoration(
                              color: GpgColors.gold,
                              boxShadow: [BoxShadow(color: GpgColors.gold, blurRadius: 12)],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Result sheet
          AnimatedPositioned(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            left: 16,
            right: 16,
            bottom: _found ? 24 : -260,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('✓ TABLE FOUND',
                      style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w900, letterSpacing: 1, fontSize: 12)),
                  const SizedBox(height: 4),
                  const Text('Steak Corner · Table 4',
                      style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w900, fontSize: 20)),
                  const SizedBox(height: 2),
                  const Text('Order from your phone and pay on the spot with GetPayGo.',
                      style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.yellow,
                        foregroundColor: AppColors.green,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      ),
                      onPressed: _start,
                      child: const Text('Start ordering', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  const _Corner({required this.alignment, required this.found});

  final Alignment alignment;
  final bool found;

  @override
  Widget build(BuildContext context) {
    final color = found ? AppColors.success : GpgColors.gold;
    final side = BorderSide(color: color, width: 5);
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        border: Border(
          top: alignment.y < 0 ? side : BorderSide.none,
          bottom: alignment.y > 0 ? side : BorderSide.none,
          left: alignment.x < 0 ? side : BorderSide.none,
          right: alignment.x > 0 ? side : BorderSide.none,
        ),
      ),
    );
  }
}
