import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:konofrontend/core/network/token_storage.dart';
import 'package:konofrontend/core/routes.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/features/auth/data/auth_repository.dart';

class StartupScreen extends ConsumerStatefulWidget {
  const StartupScreen({super.key});

  @override
  ConsumerState<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends ConsumerState<StartupScreen> {
  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final route = await _resolveStartRoute();
    if (!mounted) return;
    context.go(route);
  }

  Future<String> _resolveStartRoute() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null) return AppRoutes.roleSelection;

    try {
      final result = await ref.read(authRepositoryProvider).refresh(refreshToken);
      if (!result.success) {
        await tokenStorage.clearTokens();
        return AppRoutes.roleSelection;
      }

      await tokenStorage.saveTokens(
        accessToken: result.accessToken!,
        refreshToken: result.refreshToken!,
      );

      return AppRoutes.homeFor(result.accountType);
    } on DioException {
      return AppRoutes.roleSelection;
    }
  }

  @override
  Widget build(BuildContext context) {
    return const AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.panel),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Logo(),
                SizedBox(height: 18),
                Text(
                  'KONO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 6,
                  ),
                ),
                SizedBox(height: 48),
                SizedBox.square(
                  dimension: 26,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(26)),
        boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: const Text(
        'K',
        style: TextStyle(color: AppColors.primary, fontSize: 52, fontWeight: FontWeight.w900),
      ),
    );
  }
}
