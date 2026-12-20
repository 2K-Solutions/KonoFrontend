import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:konofrontend/core/routes.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/core/widgets/app_text_field.dart';
import 'package:konofrontend/core/widgets/bottom_action_bar.dart';
import 'package:konofrontend/core/widgets/gradient_app_bar.dart';
import 'package:konofrontend/core/widgets/screen_header.dart';
import 'package:konofrontend/features/worker/data/menu_sync.dart';
import 'package:konofrontend/features/worker/data/order_draft.dart';
import 'package:konofrontend/features/worker/domain/menu_item.dart';
import 'package:konofrontend/features/worker/presentation/send_order.dart';
import 'package:konofrontend/features/worker/presentation/widgets/item_note_dialog.dart';
import 'package:konofrontend/features/worker/presentation/widgets/order_item_tile.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key, required this.category, this.draftKey = currentOrderKey});

  final MenuCategory category;
  // Which order the picked items go to: the one being taken, or the id of an order being edited.
  final String draftKey;

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  final _searchController = TextEditingController();
  late MenuCategory _category = widget.category;
  String _query = '';
  // Shown while a new search runs so the list doesn't flash a spinner on every keystroke.
  List<MenuItem>? _previousItems;
  bool _isSending = false;

  bool get _isDrinks => _category == MenuCategory.drinks;
  bool get _isEditingOrder => widget.draftKey != currentOrderKey;

  OrderDraftNotifier get _draftNotifier => ref.read(orderDraftProvider(widget.draftKey).notifier);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _editNote(MenuItem item) async {
    final draft = ref.read(orderDraftProvider(widget.draftKey));
    final note = await showItemNoteDialog(
      context,
      itemName: item.name,
      initialNote: draft.noteOf(item.id),
    );
    if (note == null || !mounted) return;
    // Adding a note to an item that isn't ordered yet orders one; an empty note there is a no-op.
    if (note.isEmpty && draft.quantityOf(item.id) == 0) return;
    _draftNotifier.setItemNote(item, note);
  }

  Future<void> _confirm() async {
    if (_isSending) return;
    setState(() => _isSending = true);
    final completed = await sendCurrentOrder(context, ref, OrderPart.all);
    if (!mounted) return;
    setState(() => _isSending = false);
    if (completed) context.go(AppRoutes.workerHome);
  }

  void _switchCategory() {
    setState(() {
      _category = _isDrinks ? MenuCategory.food : MenuCategory.drinks;
      _searchController.clear();
      _query = '';
      _previousItems = null;
    });
  }

  Future<void> _checkMenu() async {
    final result = await ref.read(menuSyncProvider.notifier).checkForUpdates();
    if (!mounted) return;

    final message = switch (result) {
      MenuCheckResult.upToDate => 'The menu is up to date.',
      MenuCheckResult.updated => 'The menu has been updated.',
      MenuCheckResult.failed => 'Could not check the menu. Please try again.',
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(menuItemsProvider((category: _category, query: _query)));
    if (items.hasValue) _previousItems = items.value;
    final draft = ref.watch(orderDraftProvider(widget.draftKey));

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: GradientAppBar(
        automaticallyImplyLeading: false,
        bottom: _isSending
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
        actions: [
          TextButton.icon(
            onPressed: _switchCategory,
            icon: Icon(_isDrinks ? Icons.restaurant_outlined : Icons.local_bar_outlined),
            label: Text(_isDrinks ? 'Food' : 'Drinks'),
            style: TextButton.styleFrom(
              backgroundColor: AppColors.headerButton,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
              textStyle: AppTextStyles.button,
            ),
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ScreenHeader(
                  title: _isDrinks ? 'Drinks' : 'Food',
                  subtitle: 'Tap + to add items to the order.',
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _checkMenu,
                  child: items.when(
                    data: (data) => _buildList(data, draft),
                    loading: () => _previousItems == null
                        ? const Center(child: CircularProgressIndicator())
                        : _buildList(_previousItems!, draft),
                    error: (error, _) => const _ListMessage(
                      'Could not load the menu. Pull down to try again.',
                      color: AppColors.error,
                    ),
                  ),
                ),
              ),
              DecoratedBox(
                decoration: AppDecorations.searchPanel,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                  child: AppTextField(
                    label: _isDrinks ? 'Search drinks' : 'Search food',
                    hint: _isDrinks ? 'Drink name' : 'Dish name',
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    suffixIcon: const Icon(Icons.search, color: AppColors.primary, size: 22),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        style: BottomBarStyle.joined,
        actions: [
          BottomAction(icon: Icons.arrow_back, label: 'Back', onTap: () => context.pop()),
          if (_isEditingOrder)
            BottomAction(
              icon: Icons.check_circle_outline,
              label: 'Done',
              color: AppColors.success,
              onTap: () => context.pop(),
            )
          else ...[
            BottomAction(
              icon: Icons.receipt_long_outlined,
              label: draft.isEmpty ? 'Order' : 'Order (${draft.itemCount})',
              onTap: () => context.push(AppRoutes.workerCurrentOrder),
            ),
            BottomAction(
              icon: Icons.check_circle_outline,
              label: 'Send all',
              color: AppColors.success,
              onTap: _confirm,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildList(List<MenuItem> items, OrderDraft draft) {
    if (items.isEmpty && _query.isEmpty) {
      return _ListMessage(_isDrinks ? 'No drinks on the menu yet.' : 'No food on the menu yet.');
    }
    if (items.isEmpty) {
      return _ListMessage(
        _isDrinks ? 'No drinks match your search.' : 'No food matches your search.',
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 6),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        return OrderItemTile(
          name: item.name,
          isDrink: item.isDrink,
          price: item.price,
          quantity: draft.quantityOf(item.id),
          note: draft.noteOf(item.id),
          onAdd: () => _draftNotifier.changeItemQuantity(item, 1),
          onRemove: () => _draftNotifier.changeItemQuantity(item, -1),
          onEditNote: () => _editNote(item),
        );
      },
    );
  }
}

class _ListMessage extends StatelessWidget {
  const _ListMessage(this.message, {this.color = AppColors.textMuted});

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Text(
              message,
              style: TextStyle(color: color),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
