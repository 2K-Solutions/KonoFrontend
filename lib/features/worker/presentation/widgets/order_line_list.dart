import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/features/worker/data/order_draft.dart';
import 'package:konofrontend/features/worker/presentation/widgets/item_note_dialog.dart';
import 'package:konofrontend/features/worker/presentation/widgets/order_item_tile.dart';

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
        return OrderItemTile(
          name: line.name,
          isDrink: line.isDrink,
          quantity: line.quantity,
          note: line.description,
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
