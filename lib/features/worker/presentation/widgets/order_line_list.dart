import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/core/widgets/tile_icon_button.dart';
import 'package:konofrontend/features/worker/data/order_draft.dart';
import 'package:konofrontend/features/worker/domain/order.dart';
import 'package:konofrontend/features/worker/presentation/widgets/item_note_dialog.dart';

// The editable lines of an order draft, shared by the current order and edit order screens.
class OrderLineList extends ConsumerWidget {
  const OrderLineList({
    super.key,
    required this.draftKey,
    required this.emptyMessage,
    this.padding = const EdgeInsets.only(bottom: 24),
  });

  final String draftKey;
  final String emptyMessage;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lines = ref.watch(orderDraftProvider(draftKey).select((draft) => draft.lines));
    final notifier = ref.read(orderDraftProvider(draftKey).notifier);

    if (lines.isEmpty) {
      return Center(
        child: Text(
          emptyMessage,
          style: TextStyle(color: AppColors.textMuted),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.separated(
      padding: padding,
      itemCount: lines.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final line = lines[index];
        return _OrderLineTile(
          line: line,
          onRemove: () => notifier.changeQuantityAt(index, -1),
          onAdd: () => notifier.changeQuantityAt(index, 1),
          onEditNote: () async {
            final note = await showItemNoteDialog(
              context,
              itemName: line.name,
              initialNote: line.description,
            );
            if (note != null) notifier.setNoteAt(index, note);
          },
        );
      },
    );
  }
}

class _OrderLineTile extends StatelessWidget {
  const _OrderLineTile({
    required this.line,
    required this.onRemove,
    required this.onAdd,
    required this.onEditNote,
  });

  final OrderLine line;
  final VoidCallback onRemove;
  final VoidCallback onAdd;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final isLast = line.quantity == 1;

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
                line.isDrink ? Icons.local_bar_outlined : Icons.restaurant_outlined,
                color: AppColors.iconMuted,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  line.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${line.quantity}×',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _NoteButton(note: line.description, onPressed: onEditNote),
              ),
              const SizedBox(width: 8),
              TileIconButton(
                icon: isLast ? Icons.delete_outline : Icons.remove,
                onPressed: onRemove,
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
