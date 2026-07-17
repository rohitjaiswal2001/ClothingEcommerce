import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.large = false,
  });

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: large ? Colors.white70 : AppColors.border),
        borderRadius: BorderRadius.circular(large ? 10 : 18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepperButton(
            icon: quantity <= 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
            tooltip: quantity <= 1 ? 'Remove item' : 'Decrease quantity',
            onTap: onDecrement,
            large: large,
          ),
          SizedBox(
            width: large ? 34 : 28,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (Widget child, Animation<double> animation) =>
                  FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: Text(
                '$quantity',
                key: ValueKey<int>(quantity),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: large ? 15 : 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add_rounded,
            tooltip: 'Increase quantity',
            onTap: onIncrement,
            large: large,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.large,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(large ? 10 : 18),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: large ? 14 : 10,
            vertical: large ? 13 : 7,
          ),
          child: Icon(icon, size: large ? 20 : 16, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
