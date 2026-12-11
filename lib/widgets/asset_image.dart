import 'package:flutter/material.dart';

/// Asset image that shows a neutral placeholder instead of crashing
/// if a file is missing.
class SafeAssetImage extends StatelessWidget {
  const SafeAssetImage(
    this.path, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.placeholderColor = const Color(0xFFE8E4DC),
  });

  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;
  final Color placeholderColor;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: fit,
      width: width,
      height: height,
      alignment: alignment,
      errorBuilder: (context, error, stack) => Container(
        width: width,
        height: height,
        color: placeholderColor,
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported_outlined, color: Colors.black26),
      ),
    );
  }
}
