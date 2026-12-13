import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';

class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.filled = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? Colors.white : AppColors.primaryDark;
    final subtitleColor = filled ? Colors.white.withValues(alpha: 0.8) : AppColors.noteText;

    return DecoratedBox(
      decoration: filled
          ? const BoxDecoration(gradient: AppGradients.panel)
          : const BoxDecoration(color: AppColors.surface),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (filled)
                  Icon(icon, color: Colors.white, size: 48)
                else
                  Container(
                    width: 84,
                    height: 84,
                    decoration: const BoxDecoration(
                      gradient: AppGradients.iconTile,
                      borderRadius: BorderRadius.all(Radius.circular(26)),
                      boxShadow: AppShadows.card,
                    ),
                    child: Icon(icon, color: AppColors.primary, size: 40),
                  ),
                SizedBox(height: filled ? 16 : 20),
                Text(
                  title.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: subtitleColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1,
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
