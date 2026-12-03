import 'package:flutter/material.dart';

import '../../routes/router.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';

enum SnackBarType {
  warring(
    color: AppColors.warning,
    softColor: AppColors.warningSoft,
    iconData: Icons.warning_amber_rounded,
    snackLabel: 'Warning!',
  ),
  error(
    color: AppColors.error,
    softColor: AppColors.errorSoft,
    iconData: Icons.error_outline_rounded,
    snackLabel: 'Something went wrong!',
  ),
  success(
    color: AppColors.success,
    softColor: AppColors.successSoft,
    iconData: Icons.check_circle_outline_rounded,
    snackLabel: 'Completed!!',
  );

  final Color color;
  final Color softColor;
  final IconData iconData;
  final String snackLabel;

  const SnackBarType({
    required this.color,
    required this.softColor,
    required this.iconData,
    required this.snackLabel,
  });
}

class CustomSnackBar {
  static void showSnack({
    required SnackBarType snackBarType,
    required String message,
    int? maxLines = 2,
  }) {
    final context =
        navigatorKey.currentContext ?? navigatorKey.currentState?.context;
    if (context == null) {
      return;
    }
    final snackBar = SnackBar(
      content: SnackBarWidget(
        iconData: snackBarType.iconData,
        label: message,
        onPressed: () {},
        accentColor: snackBarType.color,
        softColor: snackBarType.softColor,
        isMobileView: true,
        maxLines: maxLines,
      ),
      duration: const Duration(seconds: 3),
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      dismissDirection: DismissDirection.down,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: EdgeInsets.zero,
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }
}

class SnackBarWidget extends StatefulWidget implements SnackBarAction {
  const SnackBarWidget({
    super.key,
    required this.iconData,
    required this.label,
    required this.onPressed,
    required this.accentColor,
    required this.softColor,
    required this.isMobileView,
    this.textColor,
    this.disabledTextColor,
    this.backgroundColor = AppColors.surface,
    this.labelTextStyle,
    this.disabledBackgroundColor = AppColors.surface,
    this.maxLines,
  });

  @override
  final Color? textColor;

  @override
  final Color? disabledTextColor;

  @override
  final String label;

  @override
  final VoidCallback onPressed;

  @override
  final Color backgroundColor;

  @override
  final Color disabledBackgroundColor;

  final TextStyle? labelTextStyle;
  final IconData iconData;
  final Color accentColor;
  final Color softColor;
  final int? maxLines;
  final bool isMobileView;

  @override
  State<SnackBarWidget> createState() => _SnackBarWidgetState();
}

class _SnackBarWidgetState extends State<SnackBarWidget> {
  var _fadeAnimationStart = false;
  var disposed = false;

  @override
  void initState() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!disposed) {
        setState(() {
          _fadeAnimationStart = true;
        });
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onPressed,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        curve: Curves.easeIn,
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.black10,
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: widget.softColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(widget.iconData, color: widget.accentColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 400),
                opacity: _fadeAnimationStart ? 1.0 : 0.0,
                child: Text(
                  widget.label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: widget.maxLines,
                  style:
                      widget.labelTextStyle ??
                      AppTypography.b5Medium.copyWith(
                        color: widget.textColor ?? AppColors.text,
                      ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 3,
              height: 28,
              decoration: BoxDecoration(
                color: widget.accentColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}
