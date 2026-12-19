import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';
import 'package:konofrontend/core/widgets/bold_back_button.dart';

class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GradientAppBar({
    super.key,
    this.onBack,
    this.automaticallyImplyLeading = true,
    this.title,
    this.actions,
    this.bottom,
  });

  final VoidCallback? onBack;
  final bool automaticallyImplyLeading;
  final Widget? title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final back = !automaticallyImplyLeading
        ? null
        : onBack ?? (canPop ? () => Navigator.maybePop(context) : null);

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.header),
      child: AppBar(
        forceMaterialTransparency: true,
        automaticallyImplyLeading: automaticallyImplyLeading,
        foregroundColor: Colors.white,
        leading: back == null ? null : BoldBackButton(onPressed: back),
        title: title,
        actions: actions,
        bottom: bottom,
      ),
    );
  }
}
