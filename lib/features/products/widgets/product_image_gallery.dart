import 'package:flutter/material.dart';

import '../../../core/navigation/fade_slide_route.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/shimmer_image.dart';
import '../screens/image_viewer_screen.dart';

String productImageHeroTag(int productId, int index) =>
    'product-image-$productId-$index';

/// PDP photo gallery: a swipeable main image on the white "image well",
/// with a dot indicator and a thumbnail strip below when there's more than
/// one photo. Tapping any image opens the full-screen zoomable viewer.
class ProductImageGallery extends StatefulWidget {
  const ProductImageGallery({
    super.key,
    required this.productId,
    required this.images,
  });

  final int productId;
  final List<String> images;

  @override
  State<ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<ProductImageGallery> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openViewer(int index) {
    Navigator.of(context).push(
      FadeSlideRoute<void>(
        builder: (_) => ImageViewerScreen(
          images: widget.images,
          initialIndex: index,
          heroTagBuilder: (int i) => productImageHeroTag(widget.productId, i),
        ),
      ),
    );
  }

  void _jumpTo(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> images = widget.images;
    final bool hasImages = images.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: double.infinity,
          height: 340,
          decoration: BoxDecoration(
            color: AppColors.imageWell,
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: hasImages
              ? Stack(
                  children: <Widget>[
                    PageView.builder(
                      controller: _pageController,
                      itemCount: images.length,
                      onPageChanged: (int index) =>
                          setState(() => _currentIndex = index),
                      itemBuilder: (BuildContext context, int index) {
                        return GestureDetector(
                          onTap: () => _openViewer(index),
                          child: Hero(
                            tag: productImageHeroTag(widget.productId, index),
                            child: ShimmerImage(
                              url: images[index],
                              borderRadius: BorderRadius.circular(20),
                              padding: const EdgeInsets.all(28),
                            ),
                          ),
                        );
                      },
                    ),
                    if (images.length > 1)
                      Positioned(
                        bottom: 14,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List<Widget>.generate(
                            images.length,
                            (int i) => AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _currentIndex ? 18 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: i == _currentIndex
                                    ? Colors.black87
                                    : Colors.black26,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                )
              : const Center(
                  child: Icon(Icons.image_not_supported_outlined,
                      color: Colors.black26, size: 40),
                ),
        ),
        if (images.length > 1) ...<Widget>[
          const SizedBox(height: 12),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                final bool isSelected = index == _currentIndex;
                return GestureDetector(
                  onTap: () => _jumpTo(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 64,
                    decoration: BoxDecoration(
                      color: AppColors.imageWell,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.accentSoft : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ShimmerImage(
                      url: images[index],
                      borderRadius: BorderRadius.circular(6),
                      padding: const EdgeInsets.all(6),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
