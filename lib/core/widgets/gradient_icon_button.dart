import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';

class GradientIconButton extends StatelessWidget {
  const GradientIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  static const _radius = BorderRadius.all(Radius.circular(18));

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.action, borderRadius: _radius),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: _radius,
            child: SizedBox.square(dimension: 56, child: Icon(icon, color: Colors.white, size: 26)),
          ),
        ),
      ),
    );
  }
}
