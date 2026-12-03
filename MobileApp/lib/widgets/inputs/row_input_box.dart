import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';

class RowInputBox extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final void Function()? onTap;
  final void Function(String?)? onChanged;
  final FocusNode? focusNode;
  final bool multiLine;

  const RowInputBox({
    super.key,
    required this.hintText,
    this.onChanged,
    this.controller,
    this.prefixIcon,
    this.suffixIcon,
    this.onTap,
    this.focusNode,
    this.multiLine = false,
  });

  @override
  Widget build(BuildContext context) {
    final outlineInputBorder = OutlineInputBorder(
      borderSide: const BorderSide(
        color: AppColors.grey300,
      ),
      borderRadius: BorderRadius.circular(20),
    );

    return IntrinsicHeight(
      child: TextField(
        textInputAction: TextInputAction.newline,
        keyboardType: TextInputType.multiline,
        focusNode: focusNode,
        minLines: 1,
        maxLines: null,
        onTap: onTap,
        onChanged: onChanged,
        onTapAlwaysCalled: true,
        controller: controller,
        decoration: InputDecoration(
          enabledBorder: outlineInputBorder,
          focusedBorder: outlineInputBorder,
          hintText: hintText,
          hintStyle: AppTypography.b5Regular.copyWith(color: AppColors.grey500),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          border: InputBorder.none,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}
