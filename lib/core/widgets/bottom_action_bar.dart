import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';

class BottomAction {
  const BottomAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.primary,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
}

enum BottomBarStyle { standard, raised, joined }

class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.actions, this.style = BottomBarStyle.standard});

  final List<BottomAction> actions;
  final BottomBarStyle style;

  @override
  Widget build(BuildContext context) {
    final isSoft = style != BottomBarStyle.standard;

    return DecoratedBox(
      decoration: switch (style) {
        BottomBarStyle.standard => AppDecorations.bottomBar,
        BottomBarStyle.raised => AppDecorations.raisedBottomBar,
        BottomBarStyle.joined => AppDecorations.joinedBottomBar,
      },
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final action in actions)
              Expanded(
                child: _BottomActionButton(
                  action: action,
                  labelStyle: TextStyle(
                    color: isSoft && action.color == AppColors.primary
                        ? AppColors.textSoft
                        : action.color,
                    fontWeight: isSoft ? FontWeight.w600 : FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BottomActionButton extends StatelessWidget {
  const _BottomActionButton({required this.action, required this.labelStyle});

  final BottomAction action;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: action.onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(action.icon, color: action.color, size: 28),
            const SizedBox(height: 4),
            Text(
              action.label,
              style: labelStyle.copyWith(height: 1.2),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}
