import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:konofrontend/core/network/token_storage.dart';
import 'package:konofrontend/core/routes.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/core/validators.dart';
import 'package:konofrontend/core/widgets/app_text_field.dart';
import 'package:konofrontend/core/widgets/bottom_button_scaffold.dart';
import 'package:konofrontend/features/auth/data/auth_repository.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({
    super.key,
    required this.title,
    this.nextRoute,
    this.wireToBackend = false,
    this.isOwnerLogin = false,
  });

  final String title;
  final String? nextRoute;
  final bool wireToBackend;
  final bool isOwnerLogin;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!widget.wireToBackend) {
      if (widget.nextRoute != null) context.go(widget.nextRoute!);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final repository = ref.read(authRepositoryProvider);
    final result = widget.isOwnerLogin
        ? await repository.loginOwner(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          )
        : await repository.login(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );

    if (!mounted) return;

    if (result.success) {
      await ref
          .read(tokenStorageProvider)
          .saveTokens(accessToken: result.accessToken!, refreshToken: result.refreshToken!);
      if (!mounted) return;
      context.go(AppRoutes.homeFor(result.accountType));
      return;
    }

    setState(() {
      _isLoading = false;
      _errorMessage = result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BottomButtonScaffold(
      buttonLabel: _isLoading ? 'Logging in...' : 'Log in',
      onButtonPressed: _isLoading ? () {} : _submit,
      backgroundColor: AppColors.surface,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title, style: Theme.of(context).textTheme.headlineSmall),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(_errorMessage!, style: const TextStyle(color: AppColors.error)),
              ],
              const SizedBox(height: 24),
              AppTextField(
                label: 'E-mail',
                hint: widget.isOwnerLogin ? 'owner@kono.rest' : 'worker@kono.rest',
                controller: _emailController,
                validator: Validators.email,
                keyboardType: TextInputType.emailAddress,
                maxLength: 50,
                tinted: true,
              ),
              AppTextField(
                label: 'Password',
                hint: '********',
                controller: _passwordController,
                validator: (value) => Validators.required(value, 'Password'),
                obscureText: true,
                maxLength: 32,
                tinted: true,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: EdgeInsets.zero,
                    textStyle: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  onPressed: () {},
                  child: const Text('Forgot your password?'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
