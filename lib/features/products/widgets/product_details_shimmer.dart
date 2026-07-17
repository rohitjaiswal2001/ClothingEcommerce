import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/theme/app_colors.dart';

class ProductDetailsShimmer extends StatelessWidget {
  const ProductDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _block(height: 340, radius: 20),
            const SizedBox(height: 20),
            _block(width: 110, height: 22, radius: 12),
            const SizedBox(height: 14),
            _block(height: 18),
            const SizedBox(height: 8),
            _block(width: 220, height: 18),
            const SizedBox(height: 18),
            _block(width: 100, height: 24),
            const SizedBox(height: 24),
            _block(width: 130, height: 12),
            const SizedBox(height: 12),
            _block(height: 12),
            const SizedBox(height: 8),
            _block(height: 12),
            const SizedBox(height: 8),
            _block(width: 240, height: 12),
          ],
        ),
      ),
    );
  }

  Widget _block({double? width, required double height, double radius = 6}) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
