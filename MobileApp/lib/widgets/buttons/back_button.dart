import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class BackIconButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Color? color;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? size;

  const BackIconButton({
    super.key,
    required this.onPressed,
    this.color,
    this.icon,
    this.backgroundColor,
    this.borderColor,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Container(
        width: size ?? 40,
        height: size ?? 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: backgroundColor ?? AppColors.primary50,
          border: Border.all(color: borderColor ?? AppColors.primary100),
        ),
        child: ClipOval(
          child: IconButton(
            splashRadius: size ?? 40,
            alignment: Alignment.center,
            onPressed: onPressed,
            icon: Icon(
              icon ?? Icons.arrow_back_ios_new,
              color: color ?? AppColors.primary700,
            ),
          ),
        ),
      ),
    );
  }
}
