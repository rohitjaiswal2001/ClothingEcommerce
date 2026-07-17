import 'package:flutter/material.dart';

import '../../../shared/widgets/shimmer_image.dart';

/// Full-screen photo viewer: pinch/double-tap to zoom, swipe between images,
/// drag down to dismiss. Opened by tapping any product photo on the PDP.
class ImageViewerScreen extends StatefulWidget {
  const ImageViewerScreen({
    super.key,
    required this.images,
    required this.initialIndex,
    required this.heroTagBuilder,
  });

  final List<String> images;
  final int initialIndex;

  /// Builds the same Hero tag the PDP used for the image at [index], so the
  /// zoom-in/out flight matches the tapped photo.
  final String Function(int index) heroTagBuilder;

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  late final PageController _pageController =
      PageController(initialPage: widget.initialIndex);
  late int _currentIndex = widget.initialIndex;

  // Drives the drag-to-dismiss gesture.
  Offset _dragOffset = Offset.zero;
  bool _dragging = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragging = true;
      _dragOffset += details.delta;
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final double screenHeight = MediaQuery.of(context).size.height;
    if (_dragOffset.dy.abs() > screenHeight * 0.18) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _dragging = false;
      _dragOffset = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double dismissProgress =
        (_dragOffset.dy.abs() / (screenHeight * 0.5)).clamp(0.0, 1.0);
    final double scale = _dragging ? 1 - (dismissProgress * 0.18) : 1;

    return Scaffold(
      backgroundColor: Colors.white.withValues(alpha: 1 - dismissProgress * 0.6),
      body: Stack(
        children: <Widget>[
          GestureDetector(
            onVerticalDragUpdate: _onDragUpdate,
            onVerticalDragEnd: _onDragEnd,
            child: AnimatedContainer(
              duration: _dragging ? Duration.zero : const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              transform: Matrix4.identity()
                ..translateByDouble(_dragOffset.dx, _dragOffset.dy, 0, 1)
                ..scaleByDouble(scale, scale, scale, 1),
              transformAlignment: Alignment.center,
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.images.length,
                onPageChanged: (int index) => setState(() => _currentIndex = index),
                itemBuilder: (BuildContext context, int index) {
                  return Hero(
                    tag: widget.heroTagBuilder(index),
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 4,
                      child: Center(
                        child: ShimmerImage(
                          url: widget.images[index],
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _CircleButton(
                    icon: Icons.close_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  if (widget.images.length > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_currentIndex + 1} / ${widget.images.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.6),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}
