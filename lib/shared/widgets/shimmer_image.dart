import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Network image that shows a shimmering placeholder — sized and shaped
/// exactly like the final image — until the first frame decodes, instead of
/// a spinner. Used everywhere a product photo loads: PLP cards, the PDP
/// gallery and thumbnails, and cart line thumbnails.
class ShimmerImage extends StatelessWidget {
  const ShimmerImage({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
    this.borderRadius = BorderRadius.zero,
    this.padding = EdgeInsets.zero,
  });

  final String url;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _BrokenImage(borderRadius: borderRadius);

    return Image.network(
      url,
      fit: fit,
      frameBuilder: (
        BuildContext context,
        Widget child,
        int? frame,
        bool wasSynchronouslyLoaded,
      ) {
        if (wasSynchronouslyLoaded || frame != null) {
          return Padding(
            padding: padding,
            child: child,
          );
        }
        return _ShimmerPlaceholder(borderRadius: borderRadius);
      },
      errorBuilder: (_, _, _) => _BrokenImage(borderRadius: borderRadius),
    );
  }
}

class _ShimmerPlaceholder extends StatelessWidget {
  const _ShimmerPlaceholder({required this.borderRadius});

  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Shimmer.fromColors(
        baseColor: const Color(0xFFCCCCCC),
        highlightColor: const Color(0xFFE5E5E5),
        child: Container(color: Colors.white),
      ),
    );
  }
}

class _BrokenImage extends StatelessWidget {
  const _BrokenImage({required this.borderRadius});

  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: const ColoredBox(
        color: Colors.white,
        child: Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: Colors.black26,
          ),
        ),
      ),
    );
  }
}
