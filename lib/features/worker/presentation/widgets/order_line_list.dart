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
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(20)),
        boxShadow: AppShadows.row,
      ),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 4),
              Icon(
                line.isDrink ? Icons.local_bar_outlined : Icons.restaurant_outlined,
                color: AppColors.iconMuted,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: line.name,
                    children: [
                      TextSpan(
                        text: '  ${line.quantity}×',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textDark),
                ),
              ),
              TileIconButton(
                icon: isLast ? Icons.delete_outline : Icons.remove,
                onPressed: onRemove,
                color: isLast ? AppColors.danger : null,
                tooltip: isLast ? 'Remove' : 'One less',
              ),
              IconButton(
                onPressed: onEditNote,
                icon: const Icon(Icons.edit_outlined),
                color: AppColors.textMuted,
                tooltip: 'Edit note',
              ),
              TileIconButton(icon: Icons.add, onPressed: onAdd, filled: true, tooltip: 'One more'),
            ],
          ),
          if (line.description.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(left: 38, top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: AppColors.fieldFill,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit_note, color: AppColors.primary, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line.description,
                      style: const TextStyle(color: AppColors.noteText, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
