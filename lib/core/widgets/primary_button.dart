import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = ElevatedButton.styleFrom(
      backgroundColor: Colors.transparent,
      disabledBackgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      foregroundColor: Colors.white,
      disabledForegroundColor: Colors.white70,
    );
    final text = Text(label.toUpperCase());
    final icon = this.icon;

    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.header),
        child: icon == null
            ? ElevatedButton(onPressed: onPressed, style: style, child: text)
            : ElevatedButton.icon(
                onPressed: onPressed,
                style: style,
                icon: Icon(icon),
                label: text,
              ),
      ),
    );
  }
}
