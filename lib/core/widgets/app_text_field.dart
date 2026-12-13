import 'package:flutter/material.dart';
import 'package:konofrontend/core/theme.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.maxLength,
    this.suffixIcon,
    this.onChanged,
    this.tinted = false,
  });

  final String label;
  final String hint;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? maxLength;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final bool tinted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscure = widget.obscureText;

  static const _tintedRadius = BorderRadius.all(Radius.circular(18));

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).inputDecorationTheme.labelStyle;
    final field = TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      onChanged: widget.onChanged,
      obscureText: _obscure,
      keyboardType: widget.keyboardType,
      maxLength: widget.maxLength,
      decoration: _decoration(),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: widget.tinted ? 4 : 0),
            child: Text(
              widget.label.toUpperCase(),
              style: widget.tinted
                  ? labelStyle?.copyWith(
                      color: AppColors.primaryDark,
                      fontSize: 12,
                      letterSpacing: 0.6,
                    )
                  : labelStyle,
            ),
          ),
          SizedBox(height: widget.tinted ? 14 : 6),
          field,
        ],
      ),
    );
  }

  InputDecoration _decoration() {
    final decoration = InputDecoration(
      hintText: widget.hint,
      counterText: '',
      suffixIcon: widget.obscureText
          ? IconButton(
              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _obscure = !_obscure),
            )
          : widget.suffixIcon,
    );
    if (!widget.tinted) return decoration;

    const border = OutlineInputBorder(
      borderRadius: _tintedRadius,
      borderSide: BorderSide(color: AppColors.fieldBorder, width: 1.5),
    );
    return decoration.copyWith(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      fillColor: AppColors.fieldFill,
      hintStyle: const TextStyle(color: AppColors.fieldHint),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      focusedErrorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }
}
