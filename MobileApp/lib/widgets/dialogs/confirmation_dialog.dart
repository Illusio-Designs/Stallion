import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../buttons/primary_button.dart';
import '../buttons/secondary_button.dart';

class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    required this.message,
    required this.primaryButtonText,
    required this.onPrimaryButtonPressed,
    this.secondaryButtonText,
    this.onSecondaryButtonPressed,
    this.icon,
    this.iconColor,
    this.showIcon = true,
  });
  final String message;
  final String primaryButtonText;
  final VoidCallback onPrimaryButtonPressed;
  final String? secondaryButtonText;
  final VoidCallback? onSecondaryButtonPressed;
  final IconData? icon;
  final Color? iconColor;
  final bool showIcon;

  static Future<void> show({
    required BuildContext context,
    required String message,
    required String primaryButtonText,
    required VoidCallback onPrimaryButtonPressed,
    String? secondaryButtonText,
    VoidCallback? onSecondaryButtonPressed,
    bool canTapOutside = true,
    IconData? icon,
    Color? iconColor,
    bool showIcon = true,
  }) {
    if (isShowing) {
      return Future.value();
    }
    isShowing = true;
    return showDialog<void>(
      context: context,
      barrierDismissible: canTapOutside,
      builder: (context) => ConfirmationDialog(
        message: message,
        primaryButtonText: primaryButtonText,
        onPrimaryButtonPressed: onPrimaryButtonPressed,
        secondaryButtonText: secondaryButtonText,
        onSecondaryButtonPressed: onSecondaryButtonPressed,
        icon: icon,
        iconColor: iconColor,
        showIcon: showIcon,
      ),
    ).then((_) {
      isShowing = false;
    });
  }

  static bool isShowing = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      elevation: 0.0,
      backgroundColor: Colors.transparent,
      content: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10.0,
              offset: Offset(0.0, 10.0),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showIcon) ...[
              Icon(
                icon ?? Icons.task_alt_outlined,
                size: 60,
                color: iconColor ?? AppColors.text,
              ),
              const SizedBox(height: 20),
            ],
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: AppColors.text),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 10,
              children: [
                if (secondaryButtonText != null)
                  SecondaryButton(
                    text: secondaryButtonText!,
                    onPressed: onSecondaryButtonPressed ?? () {},
                    borderRadius: 12,
                  ),
                PrimaryButton(
                  text: primaryButtonText,
                  onPressed: onPrimaryButtonPressed,
                  borderRadius: 12,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
