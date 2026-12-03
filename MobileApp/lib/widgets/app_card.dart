import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/text_styles.dart';

/// Shared card chrome matching IntenseFocus `.dash-card` / `.product-card`:
/// surface fill, hairline border, 12px radius, soft shadow.
class AppCardDecoration {
  AppCardDecoration._();

  /// `--radius-lg`
  static const double radius = 12;

  /// `--space-5` (dash-card padding)
  static const double padding = 20;

  /// `--space-4` (product-card padding)
  static const double paddingCompact = 16;

  /// `--shadow-sm`: `0 1px 2px rgba(0,0,0,0.05), 0 1px 3px rgba(0,0,0,0.07)`
  static const List<BoxShadow> shadow = [
    BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x12000000), blurRadius: 3, offset: Offset(0, 1)),
  ];

  static BorderRadius get borderRadius => BorderRadius.circular(radius);

  static BoxDecoration decoration({
    Color? color,
    bool withShadow = true,
    BorderRadius? radiusOverride,
  }) {
    return BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: radiusOverride ?? borderRadius,
      border: Border.all(color: AppColors.border),
      boxShadow: withShadow ? shadow : null,
    );
  }
}

/// Surface card wrapper used for dashboard sections, lists, and metrics.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final bool withShadow;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.withShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(AppCardDecoration.padding),
      decoration: AppCardDecoration.decoration(
        color: color,
        withShadow: withShadow,
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppCardDecoration.borderRadius,
        child: content,
      ),
    );
  }
}

/// Dashboard section card with `.dash-card h4` eyebrow title.
class AppSectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AppSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: padding ?? const EdgeInsets.all(AppCardDecoration.padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: AppTypography.c1Medium.copyWith(
              color: AppColors.textSubtle,
              letterSpacing: 0.04 * 12,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
