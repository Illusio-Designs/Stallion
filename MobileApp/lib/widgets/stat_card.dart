import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/text_styles.dart';
import 'app_card.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String value;

  /// Optional helper line under the value (dashboard metric subtext).
  final String? subtitle;

  /// Colour used for the value text. Defaults to [AppColors.text].
  final Color? accent;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppCardDecoration.padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.c1Medium.copyWith(
              color: AppColors.textSubtle,
              letterSpacing: 0.04 * 12,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.b4Bold.copyWith(
                color: accent ?? AppColors.text,
                fontSize: 22,
                height: 1.15,
              ),
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.c1Regular.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
