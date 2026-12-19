import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';

class TableBadge extends StatelessWidget {
  const TableBadge({super.key, required this.number, this.onTap});

  final int? number;
  final VoidCallback? onTap;

  static const _radius = BorderRadius.all(Radius.circular(14));

  @override
  Widget build(BuildContext context) {
    final number = this.number;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: _radius,
        boxShadow: AppShadows.row,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: _radius,
          child: Padding(
            padding: EdgeInsets.fromLTRB(6, 6, onTap != null ? 8 : 14, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: AppColors.noteFill,
                    borderRadius: BorderRadius.all(Radius.circular(9)),
                  ),
                  child: const Icon(
                    Icons.table_restaurant_outlined,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  number != null ? 'Table $number' : 'Choose a table',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, color: AppColors.iconMuted, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
