import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:konofrontend/core/network/token_storage.dart';
import 'package:konofrontend/core/routes.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/core/widgets/app_text_field.dart';
import 'package:konofrontend/core/widgets/bold_back_button.dart';
import 'package:konofrontend/core/widgets/bottom_button_scaffold.dart';
import 'package:konofrontend/core/widgets/icon_tile.dart';
import 'package:konofrontend/features/auth/data/logout.dart';
import 'package:konofrontend/features/worker/data/invite_repository.dart';
import 'package:konofrontend/features/worker/data/menu_sync.dart';

class WorkerProfileScreen extends ConsumerStatefulWidget {
  const WorkerProfileScreen({super.key});

  @override
  ConsumerState<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends ConsumerState<WorkerProfileScreen> {
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLeaving = false;

  List<TextEditingController> get _fieldControllers => [
    _fullNameController,
    _usernameController,
    _emailController,
    _phoneController,
  ];

  bool get _hasChanges => _fieldControllers.any((controller) => controller.text.trim().isNotEmpty);

  @override
  void dispose() {
    for (final controller in _fieldControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onFieldChanged(String _) => setState(() {});

  Future<void> _logout() async {
    await logout(ref);
    if (!mounted) return;
    context.go(AppRoutes.roleSelection);
  }

  Future<void> _leaveRestaurant() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave restaurant?'),
        content: const Text(
          'You will lose access to the floor system until an owner invites you again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isLeaving = true);

    final result = await ref.read(inviteRepositoryProvider).abandonRestaurant();

    if (!mounted) return;

    if (result.success) {
      await clearLocalMenu(ref);
      if (!mounted) return;
      // Startup refreshes the token so the new account type routes to the invites screen.
      context.go(AppRoutes.startup);
      return;
    }

    setState(() => _isLeaving = false);
    _showMessage(result.message);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isWorker = ref.watch(accessTokenClaimsProvider).value?['accountType'] == 'worker';

    return BottomButtonScaffold(
      buttonLabel: 'Save changes',
      buttonIcon: Icons.save_outlined,
      onButtonPressed: _hasChanges ? () {} : null,
      showAppBar: false,
      backgroundColor: AppColors.surface,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (Navigator.canPop(context))
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: BoldBackButton(
                color: AppColors.primary,
                onPressed: () => Navigator.maybePop(context),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.avatarFill,
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                        child: const Icon(Icons.person, color: AppColors.iconMuted, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Marko Marković',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          Text('Waiter #124', style: TextStyle(color: AppColors.textMuted)),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () {},
                            child: const Text(
                              'Change photo',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Full name',
                    hint: 'Marko Marković',
                    maxLength: 50,
                    controller: _fullNameController,
                    onChanged: _onFieldChanged,
                  ),
                  AppTextField(
                    label: 'Username',
                    hint: 'marko_m',
                    maxLength: 25,
                    controller: _usernameController,
                    onChanged: _onFieldChanged,
                  ),
                  AppTextField(
                    label: 'E-mail',
                    hint: 'marko.markovic@kono.rest',
                    keyboardType: TextInputType.emailAddress,
                    maxLength: 50,
                    controller: _emailController,
                    onChanged: _onFieldChanged,
                  ),
                  AppTextField(
                    label: 'Phone number',
                    hint: '+1 234 567 8900',
                    keyboardType: TextInputType.phone,
                    maxLength: 15,
                    controller: _phoneController,
                    onChanged: _onFieldChanged,
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text('SETTINGS', style: AppTextStyles.sectionLabel),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                      boxShadow: AppShadows.row,
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: false,
                          onChanged: (_) {},
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                          activeThumbColor: AppColors.primary,
                          inactiveThumbColor: AppColors.iconMuted,
                          inactiveTrackColor: AppColors.tileActiveShade,
                          trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
                          secondary: const IconTile(icon: Icons.dark_mode_outlined),
                          title: const Text('Dark mode'),
                        ),
                        const Divider(height: 1, color: AppColors.tileShade),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                          leading: const IconTile(icon: Icons.language),
                          title: const Text('Language'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'English',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: AppColors.primary),
                            ],
                          ),
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _ActionCard(icon: Icons.logout, label: 'Log out', onTap: _logout),
                  if (isWorker) ...[
                    const SizedBox(height: 12),
                    _ActionCard(
                      icon: Icons.exit_to_app,
                      label: 'Leave restaurant',
                      isBusy: _isLeaving,
                      onTap: _isLeaving ? null : _leaveRestaurant,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isBusy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isBusy;

  static const _radius = BorderRadius.all(Radius.circular(20));

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: _radius,
        boxShadow: AppShadows.row,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: _radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                isBusy
                    ? const SizedBox.square(
                        dimension: 40,
                        child: Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconTile(icon: icon),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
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
