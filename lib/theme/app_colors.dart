import 'package:flutter/material.dart';

/// Steak Corner colours, taken from the brand deck and mobile UI design.
class AppColors {
  AppColors._();

  static const Color bg = Color(0xFFFFFBF2);
  static const Color card = Color(0xFFF3EFE6);
  static const Color green = Color(0xFF0F3D25);
  static const Color greenSoft = Color(0xFF1A5236);
  static const Color red = Color(0xFFE9421E);
  static const Color yellow = Color(0xFFFFC52E);
  static const Color sage = Color(0xFFA9C4B3);
  static const Color ink = Color(0xFF1E1E1A);
  static const Color muted = Color(0xFF6E6B63);
  static const Color line = Color(0xFFE3DDD0);
  static const Color success = Color(0xFF1E8E4E);
}

/// GetPayGo brand colours (gold / navy / cream), used on the payment screens.
class GpgColors {
  GpgColors._();

  static const Color night = Color(0xFF0A1931);
  static const Color deep = Color(0xFF13274A);
  static const Color gold = Color(0xFFC6A86B);
  static const Color goldDeep = Color(0xFFA68B5B);
  static const Color goldLight = Color(0xFFE6CF9C);
  static const Color cream = Color(0xFFFDF6E9);
  static const Color line = Color(0xFFE8E0D0);
  static const Color muted = Color(0xFF6B7A90);
}

/// Returns [c] with the given opacity (0–1) without using deprecated APIs.
Color fade(Color c, double opacity) => c.withAlpha((opacity * 255).round());

/// Formats whole pesos with thousands separators, e.g. 1299 -> ₱1,299.
String peso(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
    buf.write(digits[i]);
  }
  return '${negative ? '-' : ''}₱$buf';
}
