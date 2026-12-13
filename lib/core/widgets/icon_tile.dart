import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';

class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, this.color = AppColors.primary});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        gradient: AppGradients.iconTileActive,
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: Icon(icon, color: color, size: 21),
    );
  }
}
