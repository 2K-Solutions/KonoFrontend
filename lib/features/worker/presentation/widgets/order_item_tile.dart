import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/core/widgets/tile_icon_button.dart';

class OrderItemTile extends StatelessWidget {
  const OrderItemTile({
    super.key,
    required this.name,
    required this.isDrink,
    required this.quantity,
    required this.note,
    required this.onRemove,
    required this.onAdd,
    required this.onEditNote,
    this.price,
  });

  final String name;
  final bool isDrink;
  final int quantity;
  final String note;
  final VoidCallback onRemove;
  final VoidCallback onAdd;
  final VoidCallback onEditNote;
  final double? price;

  @override
  Widget build(BuildContext context) {
    final isLast = quantity == 1;
    final price = this.price;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(20)),
        boxShadow: AppShadows.row,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isDrink ? Icons.local_bar_outlined : Icons.restaurant_outlined,
                color: AppColors.iconMuted,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              if (price != null) ...[
                const SizedBox(width: 12),
                Text(
                  '${price.toStringAsFixed(2)} €',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ],
              if (quantity > 0) ...[
                const SizedBox(width: 12),
                Text(
                  '$quantity×',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _NoteButton(note: note, onPressed: onEditNote),
              ),
              const SizedBox(width: 8),
              TileIconButton(
                icon: isLast ? Icons.delete_outline : Icons.remove,
                onPressed: quantity > 0 ? onRemove : null,
                color: isLast ? AppColors.danger : null,
                tooltip: isLast ? 'Remove' : 'One less',
              ),
              const SizedBox(width: 8),
              TileIconButton(icon: Icons.add, onPressed: onAdd, filled: true, tooltip: 'One more'),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoteButton extends StatelessWidget {
  const _NoteButton({required this.note, required this.onPressed});

  final String note;
  final VoidCallback onPressed;

  static const _radius = BorderRadius.all(Radius.circular(12));

  @override
  Widget build(BuildContext context) {
    final hasNote = note.isNotEmpty;
    final contentColor = hasNote ? AppColors.noteText : AppColors.iconMuted;

    return Material(
      color: hasNote ? AppColors.noteFill : AppColors.tileActive,
      borderRadius: _radius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: _radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: hasNote ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Icon(
                  hasNote ? Icons.edit_note : Icons.edit_outlined,
                  color: hasNote ? AppColors.primary : AppColors.iconMuted,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    hasNote ? note : 'Add a note',
                    style: TextStyle(color: contentColor, fontSize: 13),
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
