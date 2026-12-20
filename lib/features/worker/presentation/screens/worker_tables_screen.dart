import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:konofrontend/core/network/api_error.dart';
import 'package:konofrontend/core/routes.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/core/widgets/bottom_action_bar.dart';
import 'package:konofrontend/core/widgets/gradient_app_bar.dart';
import 'package:konofrontend/core/widgets/icon_tile.dart';
import 'package:konofrontend/core/widgets/screen_header.dart';
import 'package:konofrontend/features/worker/data/order_repository.dart';
import 'package:konofrontend/features/worker/domain/order.dart';
import 'package:konofrontend/features/worker/domain/table_section.dart';
import 'package:konofrontend/features/worker/presentation/widgets/table_section_picker.dart';

// The worker's open orders, one per table.
class WorkerTablesScreen extends ConsumerStatefulWidget {
  const WorkerTablesScreen({super.key});

  @override
  ConsumerState<WorkerTablesScreen> createState() => _WorkerTablesScreenState();
}

class _WorkerTablesScreenState extends ConsumerState<WorkerTablesScreen> {
  String? _busyOrderId;
  TableSection _section = TableSection.indoorOne;

  Future<void> _refresh() async {
    ref.invalidate(restaurantTablesProvider);
    ref.invalidate(myOrdersProvider);
    try {
      await ref.read(myOrdersProvider.future);
    } catch (_) {
      // The list shows the error itself.
    }
  }

  Future<void> _edit(Order order) async {
    await context.push(AppRoutes.workerEditOrderFor(order.id));
    if (mounted) ref.invalidate(myOrdersProvider);
  }

  Future<void> _showActions(Order order, int? tableNumber) async {
    final action = await showModalBottomSheet<_TableAction>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _TableActionsSheet(tableNumber: tableNumber),
    );
    if (action == null || !mounted) return;

    switch (action) {
      case _TableAction.edit:
        await _edit(order);
      case _TableAction.delete:
        await _delete(order, tableNumber == null ? 'this table' : 'table $tableNumber');
    }
  }

  Future<void> _delete(Order order, String tableLabel) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete the order for $tableLabel?'),
        content: const Text('The order and all of its items will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final repository = ref.read(orderRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busyOrderId = order.id);
    String message;
    try {
      await repository.deleteOrder(order.id);
      message = 'The order for $tableLabel was deleted.';
    } catch (error) {
      message = apiErrorMessage(error, fallback: 'Could not delete the order. Please try again.');
    }
    if (!mounted) return;
    setState(() => _busyOrderId = null);
    ref.invalidate(myOrdersProvider);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(myOrdersProvider);
    // Only used for labels, so the list still works if the tables can't be loaded.
    final tables = ref.watch(restaurantTablesProvider).value ?? const [];
    final tableNumbers = <String, int>{for (final table in tables) table.id: table.number};
    final tableSections = mockTableSections(tables);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const GradientAppBar(automaticallyImplyLeading: false),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: const ScreenHeader(title: 'Tables', subtitle: 'Your open orders by table.'),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: TableSectionPicker(
                  selected: _section,
                  onSelected: (section) => setState(() => _section = section),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: orders.when(
                    data: (data) => _buildList([
                      for (final order in data)
                        if ((tableSections[order.tableId] ?? TableSection.indoorOne) == _section)
                          order,
                    ], tableNumbers),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, _) => _ScrollableMessage(
                      apiErrorMessage(
                        error,
                        fallback: 'Could not load your orders. Pull down to retry.',
                      ),
                      color: AppColors.error,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        style: BottomBarStyle.raised,
        actions: [BottomAction(icon: Icons.arrow_back, label: 'Back', onTap: () => context.pop())],
      ),
    );
  }

  Widget _buildList(List<Order> orders, Map<String, int> tableNumbers) {
    if (orders.isEmpty) return const _ScrollableMessage('You have no open orders in this section.');

    final sorted = [...orders]
      ..sort(
        (a, b) =>
            (tableNumbers[a.tableId] ?? 1 << 16).compareTo(tableNumbers[b.tableId] ?? 1 << 16),
      );

    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: sorted.length,
      itemBuilder: (context, index) {
        final order = sorted[index];
        final number = tableNumbers[order.tableId];
        return _TableTile(
          number: number,
          isBusy: _busyOrderId == order.id,
          onTap: _busyOrderId == null ? () => _showActions(order, number) : null,
        );
      },
    );
  }
}

class _TableTile extends StatelessWidget {
  const _TableTile({required this.number, required this.isBusy, required this.onTap});

  final int? number;
  final bool isBusy;
  final VoidCallback? onTap;

  static const _radius = BorderRadius.all(Radius.circular(20));

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(borderRadius: _radius, boxShadow: AppShadows.row),
      child: Material(
        color: Colors.white,
        borderRadius: _radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: _radius,
          child: Center(
            child: isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.table_restaurant_outlined,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        number == null ? '–' : '$number',
                        semanticsLabel: number == null ? 'Table' : 'Table $number',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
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

enum _TableAction { edit, delete }

class _TableActionsSheet extends StatelessWidget {
  const _TableActionsSheet({required this.tableNumber});

  final int? tableNumber;

  static const _itemStyle = TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 20, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                tableNumber == null ? 'Table' : 'Table $tableNumber',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const IconTile(icon: Icons.edit_outlined),
              title: const Text('Edit order', style: _itemStyle),
              onTap: () => Navigator.of(context).pop(_TableAction.edit),
            ),
            ListTile(
              leading: const IconTile(icon: Icons.delete_outline, color: AppColors.danger),
              title: const Text('Delete order', style: _itemStyle),
              onTap: () => Navigator.of(context).pop(_TableAction.delete),
            ),
          ],
        ),
      ),
    );
  }
}

// RefreshIndicator needs a scrollable child, even for messages.
class _ScrollableMessage extends StatelessWidget {
  const _ScrollableMessage(this.message, {this.color = AppColors.textMuted});

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Center(
              child: Text(
                message,
                style: TextStyle(color: color),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
