import 'package:flutter/material.dart';

/// A simple shimmering placeholder used while images are loading.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.height, this.width, this.layer = 1});

  final double? height;
  final double? width;

  /// Controls the opacity depth — higher layers are slightly darker.
  final int layer;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.04 * layer),
        borderRadius: BorderRadiusGeometry.circular(10),
      ),
    );
  }
}
