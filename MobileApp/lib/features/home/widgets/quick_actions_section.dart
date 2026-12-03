import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/app_card.dart';

class QuickActionItem {
  final IconData icon;
  final String label;
  final String desc;
  final VoidCallback onTap;
  final bool primary;

  const QuickActionItem({
    required this.icon,
    required this.label,
    required this.desc,
    required this.onTap,
    this.primary = false,
  });
}

/// Role-specific quick actions matching IntenseFocus dashboard cards.
class QuickActionsSection extends StatelessWidget {
  final List<QuickActionItem> actions;

  const QuickActionsSection({super.key, required this.actions});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppCardDecoration.paddingCompact),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: AppTypography.b4Medium.copyWith(color: AppColors.text),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= Breakpoints.phone;
              if (!wide || actions.length < 2) {
                return Column(
                  children: [
                    for (var i = 0; i < actions.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i == actions.length - 1 ? 0 : 8,
                        ),
                        child: _QuickActionCard(action: actions[i]),
                      ),
                  ],
                );
              }

              final cols = actions.length.clamp(2, 3);
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final action in actions)
                    SizedBox(
                      width: (constraints.maxWidth - 8 * (cols - 1)) / cols,
                      child: _QuickActionCard(action: action),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final QuickActionItem action;

  const _QuickActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    final primary = action.primary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: primary ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: primary ? Colors.transparent : AppColors.borderStrong,
            ),
            boxShadow: primary
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : AppCardDecoration.shadow,
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: primary
                        ? AppColors.textOnPrimary.withValues(alpha: 0.15)
                        : AppColors.primary50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    action.icon,
                    size: 20,
                    color: primary
                        ? AppColors.textOnPrimary
                        : AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        action.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.b5Medium.copyWith(
                          color: primary
                              ? AppColors.textOnPrimary
                              : AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        action.desc,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.c1Regular.copyWith(
                          color: primary
                              ? AppColors.textOnPrimary.withValues(alpha: 0.7)
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: primary
                      ? AppColors.textOnPrimary.withValues(alpha: 0.8)
                      : AppColors.textSubtle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
