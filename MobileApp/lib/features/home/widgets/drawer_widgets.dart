import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../utils/image_asset_paths.dart';

/// Compact drawer logo without a dark brand strip (logo is dark-on-light).
class DrawerLogoHeader extends StatelessWidget {
  const DrawerLogoHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Image(
          image: AssetImage(ImageAssetPaths.logoBig),
          height: 36,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// Tints light/white PNG icons so they remain visible on light surfaces.
class DrawerAssetIcon extends StatelessWidget {
  final String assetPath;
  final double size;

  const DrawerAssetIcon(this.assetPath, {super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: AppColors.text,
      colorBlendMode: BlendMode.srcIn,
    );
  }
}
