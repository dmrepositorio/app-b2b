import 'package:flutter/material.dart';

class BaseImageDisplay extends StatelessWidget {
  const BaseImageDisplay({
    super.key,
    this.child,
    this.imageUrl,
    this.imageUrls,
    this.imagePreview = false,
    this.imageIndex,
    this.onTap,
    this.height,
    this.width,
    this.borderRadius,
    this.assetAlternative,
  });

  final Widget? child;
  final String? imageUrl;
  final List<String>? imageUrls;
  final bool imagePreview;
  final int? imageIndex;
  final VoidCallback? onTap;
  final double? height;
  final double? width;
  final double? borderRadius;
  final dynamic assetAlternative;

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      final image = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius ?? 0),
        child: Image.network(imageUrl!, height: height, width: width, fit: BoxFit.cover),
      );
      if (onTap != null) {
        return GestureDetector(onTap: onTap, child: image);
      }
      return image;
    }
    return SizedBox(
      height: height,
      width: width,
      child: child ?? const Icon(Icons.image_outlined),
    );
  }
}
