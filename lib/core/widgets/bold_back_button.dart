import 'package:flutter/material.dart';

class BoldBackButton extends StatelessWidget {
  const BoldBackButton({super.key, required this.onPressed, this.color});

  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: BoldBackArrow(color: color),
    );
  }
}

class BoldBackArrow extends StatelessWidget {
  const BoldBackArrow({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(24),
      painter: _ArrowPainter(color ?? IconTheme.of(context).color ?? Colors.white),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final arrow = Path()
      ..moveTo(11.5, 5)
      ..lineTo(4.5, 12)
      ..lineTo(11.5, 19)
      ..moveTo(5, 12)
      ..lineTo(20, 12);
    canvas.drawPath(arrow, paint);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => oldDelegate.color != color;
}
