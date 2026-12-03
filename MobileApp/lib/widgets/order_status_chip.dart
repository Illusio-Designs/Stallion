import 'package:flutter/material.dart';

import '../data/models/order_model.dart';
import '../theme/app_colors.dart';
import '../theme/text_styles.dart';

class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusChip({super.key, required this.status});

  static ({Color bg, Color fg, String label}) _style(OrderStatus s) {
    return switch (s) {
      OrderStatus.pending => (
        bg: const Color(0xFFFEF3C7),
        fg: const Color(0xFF92400E),
        label: 'PENDING',
      ),
      OrderStatus.processed => (
        bg: const Color(0xFFDBEAFE),
        fg: const Color(0xFF1E40AF),
        label: 'PROCESSING',
      ),
      OrderStatus.dispatched => (
        bg: const Color(0xFFD1FAE5),
        fg: const Color(0xFF065F46),
        label: 'DISPATCHED',
      ),
      OrderStatus.partiallyDispatched => (
        bg: const Color(0xFFFFEDD5),
        fg: const Color(0xFF9A3412),
        label: 'PART. DISPATCH',
      ),
      OrderStatus.holdByTray => (
        bg: const Color(0xFFF3F4F6),
        fg: AppColors.grey700,
        label: 'HOLD BY TREY',
      ),
      OrderStatus.completed => (
        bg: const Color(0xFFD1FAE5),
        fg: const Color(0xFF065F46),
        label: 'COMPLETED',
      ),
      OrderStatus.cancelled => (
        bg: const Color(0xFFFEE2E2),
        fg: const Color(0xFF991B1B),
        label: 'CANCELLED',
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = _style(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: s.bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        s.label,
        style: AppTypography.c2Bold.copyWith(color: s.fg),
      ),
    );
  }
}
