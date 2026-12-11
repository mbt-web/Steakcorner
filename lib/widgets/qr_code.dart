import 'package:flutter/material.dart';

/// A QR-looking pattern for the demo (not a scannable code).
class DemoQr extends StatelessWidget {
  const DemoQr({super.key, required this.size, this.seed = 3, this.color = const Color(0xFF0A1931)});

  final double size;
  final int seed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size, height: size, child: CustomPaint(painter: _QrPainter(seed, color)));
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.seed, this.color);

  final int seed;
  final Color color;

  static const int n = 21;

  double _rand(int i) {
    // Deterministic pseudo random in [0, 1).
    var x = (i * 1103515245 + seed * 12345 + 7) & 0x7fffffff;
    x = (x * 1103515245 + 12345) & 0x7fffffff;
    return (x % 1000) / 1000.0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / n;
    final white = Paint()..color = Colors.white;
    final ink = Paint()..color = color;
    canvas.drawRect(Offset.zero & size, white);

    bool inFinder(int x, int y) => (x < 8 && y < 8) || (x > 12 && y < 8) || (x < 8 && y > 12);

    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (!inFinder(x, y) && _rand(y * n + x) > 0.5) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell + 0.4, cell + 0.4), ink);
        }
      }
    }

    void finder(int fx, int fy) {
      canvas.drawRect(Rect.fromLTWH(fx * cell, fy * cell, 7 * cell, 7 * cell), ink);
      canvas.drawRect(Rect.fromLTWH((fx + 1) * cell, (fy + 1) * cell, 5 * cell, 5 * cell), white);
      canvas.drawRect(Rect.fromLTWH((fx + 2) * cell, (fy + 2) * cell, 3 * cell, 3 * cell), ink);
    }

    finder(0, 0);
    finder(14, 0);
    finder(0, 14);
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) => oldDelegate.seed != seed || oldDelegate.color != color;
}
