import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:konofrontend/core/routes.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/core/widgets/gradient_app_bar.dart';
import 'package:konofrontend/core/widgets/gradient_icon_button.dart';
import 'package:konofrontend/core/widgets/icon_tile.dart';
import 'package:konofrontend/core/widgets/raised_menu_card.dart';
import 'package:konofrontend/features/auth/data/logout.dart';
import 'package:konofrontend/features/owner/data/restaurant_repository.dart';
import 'package:konofrontend/features/owner/selected_restaurant_provider.dart';

class OwnerHomeScreen extends ConsumerWidget {
  const OwnerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restaurant = ref.watch(selectedRestaurantProvider);
    final restaurantCount = ref.watch(myRestaurantsProvider).value?.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: GradientAppBar(
        title: restaurant != null
            ? Text(restaurant.name, style: const TextStyle(fontWeight: FontWeight.w700))
            : null,
      ),
      drawer: _OwnerDrawer(canChangeRestaurant: restaurantCount > 1),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('You are in charge', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('Manage your restaurant.', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 24),
              Expanded(
                child: RaisedMenuCard(
                  icon: Icons.payments_outlined,
                  label: 'Revenue',
                  onTap: () {},
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RaisedMenuCard(icon: Icons.bar_chart, label: 'Statistics', onTap: () {}),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RaisedMenuCard(
                  icon: Icons.groups_outlined,
                  label: 'Staff list',
                  onTap: () {},
                ),
              ),
              const SizedBox(height: 72),
            ],
          ),
        ),
      ),
      floatingActionButton: GradientIconButton(
        icon: Icons.person_add_alt_1,
        tooltip: 'Invite a worker',
        onPressed: () => context.push(AppRoutes.ownerInviteWorker),
      ),
    );
  }
}

class _OwnerDrawer extends ConsumerWidget {
  const _OwnerDrawer({required this.canChangeRestaurant});

  final bool canChangeRestaurant;

  static const _itemStyle = TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark);

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await logout(ref);
    if (!context.mounted) return;
    context.go(AppRoutes.roleSelection);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            if (canChangeRestaurant)
              ListTile(
                leading: const IconTile(icon: Icons.storefront_outlined),
                title: const Text('Change restaurant', style: _itemStyle),
                onTap: () {
                  Navigator.of(context).pop();
                  context.push(AppRoutes.restaurantSelection);
                },
              ),
            const Spacer(),
            ListTile(
              leading: const IconTile(icon: Icons.logout),
              title: const Text('Log out', style: _itemStyle),
              onTap: () => _logout(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
