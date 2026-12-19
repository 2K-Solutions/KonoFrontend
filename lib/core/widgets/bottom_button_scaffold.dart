import 'package:flutter/material.dart';
import 'package:konofrontend/core/widgets/gradient_app_bar.dart';
import 'package:konofrontend/core/widgets/primary_button.dart';

class BottomButtonScaffold extends StatelessWidget {
  const BottomButtonScaffold({
    super.key,
    required this.body,
    required this.buttonLabel,
    required this.onButtonPressed,
    this.buttonIcon,
    this.showAppBar = true,
    this.backgroundColor,
  });

  final Widget body;
  final String buttonLabel;
  final VoidCallback? onButtonPressed;
  final IconData? buttonIcon;
  final bool showAppBar;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: showAppBar ? const GradientAppBar() : null,
      body: SafeArea(bottom: false, child: body),
      bottomNavigationBar: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          child: PrimaryButton(label: buttonLabel, icon: buttonIcon, onPressed: onButtonPressed),
        ),
      ),
    );
  }
}
