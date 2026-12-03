import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../../utils/image_asset_paths.dart';

class CommonFooter extends StatelessWidget {
  const CommonFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage(ImageAssetPaths.footerImage),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                ImageAssetPaths.logoBig,
                height: 100,
                alignment: Alignment.centerLeft,
              ),
              const SizedBox(height: 24),
              Text(
                'Quick Links',
                style: AppTypography.b4Bold.copyWith(
                  color: AppColors.textOnPrimary,
                ),
              ),
              const SizedBox(height: 12),
              const _FooterLink(text: 'About'),
              const SizedBox(height: 8),
              const _FooterLink(text: 'Privacy policy'),
              const SizedBox(height: 8),
              const _FooterLink(text: 'FAQ'),
              const SizedBox(height: 24),
              Text(
                'Contact and Support',
                style: AppTypography.b4Bold.copyWith(
                  color: AppColors.textOnPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '+1(800)123-4567',
                style: AppTypography.b5Regular.copyWith(
                  color: AppColors.textOnPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'support@stallion.com',
                style: AppTypography.b5Regular.copyWith(
                  color: AppColors.textOnPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String text;

  const _FooterLink({required this.text});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // Handle link tap
      },
      child: Text(
        text,
        style: AppTypography.b5Regular.copyWith(color: AppColors.textOnPrimary),
      ),
    );
  }
}
