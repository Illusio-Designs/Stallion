import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';

class CustomDropdown<T> extends StatefulWidget {
  const CustomDropdown({
    super.key,
    required this.dropdownValues,
    this.value,
    this.onChanged,
    this.backgroundColor,
    this.dropdownColor,
    this.focusColor,
    this.label,
    this.placeholder,
    this.itemBuilder,
  });
  final List<T> dropdownValues;
  final T? value;
  final void Function(T?)? onChanged;
  final Color? backgroundColor;
  final Color? dropdownColor;
  final Color? focusColor;
  final String? label;
  final String? placeholder;
  final DropdownMenuItem<T> Function(T value)? itemBuilder;

  @override
  State<CustomDropdown<T>> createState() => _CustomDropdownState<T>();
}

class _CustomDropdownState<T> extends State<CustomDropdown<T>> {
  @override
  Widget build(BuildContext context) {
    final outline = OutlineInputBorder(
      borderSide: const BorderSide(color: AppColors.grey300, width: 1),
      borderRadius: BorderRadius.circular(15),
    );
    final focusOutline = OutlineInputBorder(
      borderSide: const BorderSide(color: AppColors.primary400, width: 2),
      borderRadius: BorderRadius.circular(15),
    );

    List<DropdownMenuItem<T>> items = widget.dropdownValues.map((e) {
      if (widget.itemBuilder != null) {
        return widget.itemBuilder!(e);
      }
      return DropdownMenuItem<T>(
        value: e,
        alignment: Alignment.centerLeft,
        child: Text(
          e.toString(),
          style: AppTypography.b5Regular.copyWith(color: AppColors.grey900),
        ),
      );
    }).toList();

    return Column(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Text(
            widget.label!,
            style: AppTypography.b5Medium.copyWith(color: AppColors.grey900),
          ),
        DropdownButtonFormField<T>(
          initialValue: widget.value,
          dropdownColor: widget.dropdownColor ?? AppColors.surface,
          borderRadius: BorderRadius.circular(15),
          icon: const Icon(
            CupertinoIcons.chevron_down,
            color: AppColors.grey600,
          ),
          iconSize: 20,
          decoration: InputDecoration(
            filled: true,
            fillColor: widget.backgroundColor ?? AppColors.grey100,
            focusedBorder: focusOutline,
            enabledBorder: outline,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 0,
            ),
            hintText: widget.value == null
                ? (widget.placeholder ?? widget.label)
                : null,
            hintStyle: AppTypography.b5Regular.copyWith(
              color: AppColors.grey500,
            ),
          ),
          items: items,
          focusColor: widget.focusColor ?? AppColors.grey100,
          onChanged: widget.onChanged,
        ),
      ],
    );
  }
}
