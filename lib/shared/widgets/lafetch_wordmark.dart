import 'package:flutter/material.dart';

class LaFetchWordmark extends StatelessWidget {
  const LaFetchWordmark({super.key, this.height = 28});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/lafetch_logo_white.png',
      // 'assets/images/lafetch_logo_black.png',
      height: height + 50,
      fit: BoxFit.contain,
    );
  }
}
