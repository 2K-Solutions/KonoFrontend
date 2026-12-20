import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';

class RaisedMenuCard extends StatelessWidget {
  const RaisedMenuCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool compact;

  static const _radius = BorderRadius.all(Radius.circular(26));

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(borderRadius: _radius, boxShadow: AppShadows.card),
      child: Material(
        color: Colors.white,
        borderRadius: _radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: compact ? 60 : 76,
                  height: compact ? 60 : 76,
                  decoration: BoxDecoration(
                    gradient: AppGradients.iconTile,
                    borderRadius: BorderRadius.circular(compact ? 19 : 24),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: compact ? 27 : 34),
                ),
                SizedBox(height: compact ? 12 : 18),
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
