import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';

/// Compact − / qty / + control for cart quantity.
class QuantitySelector extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool isAvailable;
  final bool expanded;

  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.isAvailable = true,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final qtyLabel = Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        border: Border.symmetric(
          vertical: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Text(
        quantity.toString().padLeft(2, '0'),
        style: AppTypography.b5Medium.copyWith(color: AppColors.text),
      ),
    );

    final row = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      children: [
        _QuantityButton(
          icon: Icons.remove,
          onTap: onDecrement,
          isEnabled: isAvailable && quantity > 0,
        ),
        if (expanded) Expanded(child: qtyLabel) else qtyLabel,
        _QuantityButton(
          icon: Icons.add,
          onTap: onIncrement,
          isEnabled: isAvailable,
        ),
      ],
    );

    return Container(
      width: expanded ? double.infinity : null,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: row,
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isEnabled;

  const _QuantityButton({
    required this.icon,
    required this.onTap,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isEnabled ? AppColors.primary : AppColors.grey200,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isEnabled ? AppColors.textOnPrimary : AppColors.grey500,
        ),
      ),
    );
  }
}
