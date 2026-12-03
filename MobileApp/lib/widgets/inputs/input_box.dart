import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';

class InputBox extends HookWidget {
  final String label;
  final String hintText;
  final TextEditingController? controller;
  final bool obscureText;
  final String? Function(String?)? validator;
  final bool showLabel;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final double? borderRadius;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final bool showBorder;
  final bool multiLine;

  const InputBox({
    super.key,
    this.label = '',
    required this.hintText,
    this.controller,
    this.obscureText = false,
    this.showLabel = true,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.borderRadius,
    this.onChanged,
    this.onSubmitted,
    this.showBorder = true,
    this.multiLine = false,
  });

  @override
  Widget build(BuildContext context) {
    final isHidden = useState<bool>(true);
    return Column(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel)
          Text(
            label,
            style: AppTypography.b5Medium.copyWith(color: AppColors.grey900),
          ),
        Container(
          decoration: BoxDecoration(
            border: showBorder ? Border.all(color: AppColors.grey200) : null,
            borderRadius: BorderRadius.circular(borderRadius ?? 48),
          ),
          child: TextFormField(
            maxLines: multiLine ? 3 : 1,
            onChanged: onChanged,
            onFieldSubmitted: onSubmitted,
            controller: controller,
            textInputAction: textInputAction,
            obscureText: obscureText ? isHidden.value : false,
            validator: validator,
            inputFormatters: inputFormatters,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTypography.b5Regular.copyWith(
                color: AppColors.grey500,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
              border: InputBorder.none,
              suffixIcon: obscureText
                  ? IconButton(
                      icon: Icon(
                        isHidden.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.grey,
                      ),
                      onPressed: () => isHidden.value = !isHidden.value,
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
