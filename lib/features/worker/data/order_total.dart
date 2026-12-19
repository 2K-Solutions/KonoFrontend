import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:konofrontend/features/worker/data/menu_database.dart';
import 'package:konofrontend/features/worker/data/order_draft.dart';

final orderTotalProvider = FutureProvider.autoDispose.family<double, String>((ref, draftKey) async {
  final lines = ref.watch(orderDraftProvider(draftKey)).lines;
  final menu = await ref.watch(menuDatabaseProvider).getByIds(lines.map((line) => line.menuItemId));
  return lines.fold<double>(
    0,
    (sum, line) => sum + (menu[line.menuItemId]?.price ?? 0) * line.quantity,
  );
});
