import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/features/worker/data/order_draft.dart';
import 'package:konofrontend/features/worker/data/order_total.dart';

class OrderTotal extends ConsumerWidget {
  const OrderTotal({super.key, required this.draftKey});

  final String draftKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEmpty = ref.watch(orderDraftProvider(draftKey)).isEmpty;
    final total = ref.watch(orderTotalProvider(draftKey)).value;
    if (isEmpty || total == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 4, 28, 16),
      child: Row(
        children: [
          Text(
            'TOTAL',
            style: AppTextStyles.sectionLabel.copyWith(color: AppColors.textMuted, fontSize: 13),
          ),
          const Spacer(),
          Text(
            '${total.toStringAsFixed(2)} €',
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }
}
