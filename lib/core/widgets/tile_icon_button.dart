import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';

class TileIconButton extends StatelessWidget {
  const TileIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.filled = false,
    this.color,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;
  final Color? color;
  final String? tooltip;

  static const _radius = BorderRadius.all(Radius.circular(14));

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    final gradient = filled
        ? AppGradients.action
        : isEnabled
        ? AppGradients.iconTileActive
        : AppGradients.iconTile;
    final iconColor = filled
        ? Colors.white
        : isEnabled
        ? color ?? AppColors.primary
        : AppColors.iconDisabled;

    final button = Material(
      type: MaterialType.transparency,
      child: Ink(
        width: 40,
        height: 40,
        decoration: BoxDecoration(gradient: gradient, borderRadius: _radius),
        child: InkWell(
          onTap: onPressed,
          borderRadius: _radius,
          child: Icon(icon, color: iconColor, size: 21),
        ),
      ),
    );

    final message = tooltip;
    return message == null ? button : Tooltip(message: message, child: button);
  }
}
