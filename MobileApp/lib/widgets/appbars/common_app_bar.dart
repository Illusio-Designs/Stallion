import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../../utils/image_asset_paths.dart';
import '../buttons/back_button.dart';

class CommonAppBar {
  static AppBar getAppBar(
    BuildContext context, {
    Widget? trailWidget,
    bool hideBackButton = false,
    Widget? leading,
    String? titleText,
  }) {
    return AppBar(
      automaticallyImplyLeading: false,
      leading:
          leading ??
          (context.canPop() && !hideBackButton
              ? BackIconButton(
                  onPressed: () => context.pop(),
                  backgroundColor: Colors.transparent,
                  borderColor: Colors.transparent,
                  color: AppColors.text,
                )
              : null),
      title: titleText != null
          ? Text(
              titleText,
              style: AppTypography.b4Bold.copyWith(color: AppColors.text),
            )
          : Container(
              // Logo asset is white-on-black; keep a brand strip so it stays visible.
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Image.asset(
                ImageAssetPaths.logoBig,
                width: 100,
                height: 40,
              ),
            ),
      centerTitle: titleText == null,
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
      actions: [if (trailWidget != null) trailWidget],
    );
  }
}
