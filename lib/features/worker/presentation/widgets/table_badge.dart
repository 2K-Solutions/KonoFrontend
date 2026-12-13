import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';

// The table-number tile in the top corner of the order screens.
class TableBadge extends StatelessWidget {
  const TableBadge({super.key, required this.number, this.onTap});

  final int? number;
  final VoidCallback? onTap;

  static const _radius = BorderRadius.all(Radius.circular(20));

  @override
  Widget build(BuildContext context) {
    final number = this.number;

    return Tooltip(
      message: number != null ? 'Table $number' : 'Choose a table',
      child: DecoratedBox(
        decoration: number != null
            ? const BoxDecoration(gradient: AppGradients.action, borderRadius: _radius)
            : const BoxDecoration(
                color: Colors.white,
                borderRadius: _radius,
                boxShadow: AppShadows.row,
              ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: _radius,
            child: SizedBox.square(
              dimension: 60,
              child: number != null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'TABLE',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          '$number',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    )
                  : const Icon(Icons.table_restaurant_outlined, color: AppColors.primary, size: 26),
            ),
          ),
        ),
      ),
    );
  }
}
