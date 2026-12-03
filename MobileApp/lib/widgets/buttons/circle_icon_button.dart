import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';

class CircularIconButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData iconData;
  final Widget? iconWidget;
  final double size;
  final double rightPadding;
  final bool isSelected;
  final Color? backgroundColor;
  final bool isBorder;
  final Color? borderColor;
  final Color? iconColor;
  final String? label;
  final double? iconSize;
  final TextStyle? labelStyle;

  const CircularIconButton({
    super.key,
    required this.onPressed,
    this.iconData = Icons.import_contacts,
    this.iconWidget,
    this.size = 40,
    this.rightPadding = 15,
    this.isSelected = false,
    this.backgroundColor,
    this.isBorder = true,
    this.borderColor,
    this.iconColor,
    this.label,
    this.iconSize,
    this.labelStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: rightPadding),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: backgroundColor ??
              (isSelected ? AppColors.primary300 : AppColors.white100),
          border: isBorder
              ? Border.all(color: borderColor ?? AppColors.grey200)
              : null,
        ),
        child: GestureDetector(
          onTap: onPressed,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              iconWidget ??
                  Icon(
                    iconData,
                    color: iconColor ??
                        (isSelected ? AppColors.white100 : AppColors.grey900),
                  ),
              if (label != null)
                Text(
                  label!,
                  style: labelStyle ??
                      AppTypography.c2Regular.copyWith(
                        color: AppColors.grey800,
                      ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
