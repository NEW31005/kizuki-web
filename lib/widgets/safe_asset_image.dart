import 'package:flutter/material.dart';

class SafeAssetImage extends StatelessWidget {
  final String path;
  final double size;
  final BorderRadius? radius;

  const SafeAssetImage(
    this.path, {
    super.key,
    this.size = 56,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.cover,
      // ← ここがポイント：失敗してもUIを崩さない
      errorBuilder: (_, __, ___) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: radius ?? BorderRadius.circular(12),
        ),
        child: const Icon(Icons.image_not_supported),
      ),
    );
    if (radius == null) return img;
    return ClipRRect(borderRadius: (radius ?? BorderRadius.zero), child: img);
  }
}
