import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';

class RaisedMenuCard extends StatelessWidget {
  const RaisedMenuCard({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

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
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    gradient: AppGradients.iconTile,
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 34),
                ),
                const SizedBox(height: 18),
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
