import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class StormBackground extends StatelessWidget {
  const StormBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF2A1850),
            Color(0xFF150D2E),
            AppColors.background,
          ],
          stops: <double>[0.0, 0.28, 0.60],
        ),
      ),
      child: child,
    );
  }
}
