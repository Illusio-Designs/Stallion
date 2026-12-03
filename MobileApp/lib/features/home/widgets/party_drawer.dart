import 'package:flutter/material.dart';

import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/image_asset_paths.dart';
import 'drawer_widgets.dart';

class PartyDrawer extends StatelessWidget {
  const PartyDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DrawerLogoHeader(),
            const Divider(color: AppColors.border, height: 1),
            ListTile(
              leading: const DrawerAssetIcon(ImageAssetPaths.orderIcon),
              title: Text(
                'Orders',
                style: AppTypography.b4Medium.copyWith(color: AppColors.text),
              ),
              onTap: () {
                Navigator.of(context).pop();
                RouterHelper.push(context, AppRoutes.ordersDashboard.name);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.settings_rounded,
                color: AppColors.text,
              ),
              title: Text(
                'Settings',
                style: AppTypography.b4Medium.copyWith(color: AppColors.text),
              ),
              onTap: () {
                Navigator.of(context).pop();
                RouterHelper.push(context, AppRoutes.profile.name);
              },
            ),
          ],
        ),
      ),
    );
  }
}
