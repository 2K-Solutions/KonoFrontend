import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/features/worker/domain/table_section.dart';

class TableSectionPicker extends StatelessWidget {
  const TableSectionPicker({super.key, required this.selected, required this.onSelected});

  final TableSection selected;
  final ValueChanged<TableSection> onSelected;

  static const _radius = BorderRadius.all(Radius.circular(12));

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
        boxShadow: AppShadows.row,
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final section in TableSection.values) Expanded(child: _buildItem(section)),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(TableSection section) {
    final isSelected = section == selected;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          height: 40,
          decoration: BoxDecoration(
            gradient: isSelected ? AppGradients.action : null,
            borderRadius: _radius,
          ),
          child: InkWell(
            onTap: () => onSelected(section),
            borderRadius: _radius,
            child: Center(
              child: Text(
                section.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColors.textSoft,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
