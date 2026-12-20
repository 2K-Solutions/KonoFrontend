import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:konofrontend/core/network/token_storage.dart';
import 'package:konofrontend/core/routes.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/core/widgets/gradient_app_bar.dart';
import 'package:konofrontend/core/widgets/icon_tile.dart';
import 'package:konofrontend/core/widgets/raised_menu_card.dart';
import 'package:konofrontend/core/widgets/screen_header.dart';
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
      drawer: _OwnerDrawer(
        restaurantName: restaurant?.name,
        canChangeRestaurant: restaurantCount > 1,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            children: [
              const ScreenHeader(title: 'You are in charge', subtitle: 'Manage your restaurant.'),
              const SizedBox(height: 24),
              Expanded(
                child: RaisedMenuCard(
                  icon: Icons.payments_outlined,
                  label: 'Revenue',
                  compact: true,
                  onTap: () {},
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RaisedMenuCard(
                  icon: Icons.bar_chart,
                  label: 'Statistics',
                  compact: true,
                  onTap: () {},
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RaisedMenuCard(
                  icon: Icons.groups_outlined,
                  label: 'Staff list',
                  compact: true,
                  onTap: () {},
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RaisedMenuCard(
                  icon: Icons.person_add_alt_1,
                  label: 'Add workers',
                  compact: true,
                  onTap: () => context.push(AppRoutes.ownerInviteWorker),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OwnerDrawer extends ConsumerWidget {
  const _OwnerDrawer({required this.restaurantName, required this.canChangeRestaurant});

  final String? restaurantName;
  final bool canChangeRestaurant;

  static const _itemStyle = TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark);

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await logout(ref);
    if (!context.mounted) return;
    context.go(AppRoutes.roleSelection);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final email = ref.watch(accessTokenClaimsProvider).value?['email'] as String?;

    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      gradient: AppGradients.action,
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                    ),
                    child: const Icon(Icons.storefront_outlined, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          restaurantName ?? 'Your restaurant',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.textDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email ?? 'Owner',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.tileShade),
            const SizedBox(height: 8),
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
              title: Text('Log out', style: _itemStyle.copyWith(color: AppColors.primary)),
              onTap: () => _logout(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
