import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../data/models/order_model.dart';
import '../../../data/models/salesman_target.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/extension/date_utility.dart';
import '../../../widgets/app_card.dart';

class SalesmanTargetCard extends StatefulWidget {
  final SalesmanTargetModel target;

  const SalesmanTargetCard({super.key, required this.target});

  @override
  State<SalesmanTargetCard> createState() => _SalesmanTargetCardState();
}

class _SalesmanTargetCardState extends State<SalesmanTargetCard> {
  static Color _statusColor(SalesmanTargetStatus status) {
    switch (status) {
      case SalesmanTargetStatus.pending:
        return AppColors.grey600;
      case SalesmanTargetStatus.completed:
        return Colors.green;
      case SalesmanTargetStatus.cancelled:
        return Colors.red;
    }
  }

  static String _statusLabel(SalesmanTargetStatus status) {
    return status.name[0].toUpperCase() + status.name.substring(1);
  }

  static String _orderTypeLabel(OrderType? type) {
    if (type == null) return '—';
    // OrderType already has a nice label via `name`
    return type.name;
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.target;

    final total = target.targetAmount;
    final completed = (target.completedAmount ?? 0.0).clamp(0.0, total);
    final remaining = (total - completed).clamp(0.0, total);
    final percent = total <= 0 ? 0.0 : (completed / total);
    final percentLabel = '${(percent * 100).toStringAsFixed(0)}%';

    return Container(
      padding: const EdgeInsets.all(AppCardDecoration.paddingCompact),
      decoration: AppCardDecoration.decoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _TargetPieChart(
            percentLabel: percentLabel,
            completed: completed,
            remaining: remaining,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _orderTypeLabel(target.orderType),
                      style: AppTypography.b4Bold.copyWith(
                        color: AppColors.primary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _statusColor(
                          target.targetStatus,
                        ).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _statusLabel(target.targetStatus),
                        style: AppTypography.c1Medium.copyWith(
                          color: _statusColor(target.targetStatus),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${target.startDate.convertToDisplay()} - '
                  '${target.endDate.convertToDisplay()}',
                  style: AppTypography.b5Regular.copyWith(
                    color: AppColors.grey600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '₹ ${completed.toStringAsFixed(0)} / ${total.toStringAsFixed(0)} completed',
                  style: AppTypography.b5Regular.copyWith(
                    color: AppColors.grey700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Description',
                  style: AppTypography.b5Medium.copyWith(
                    color: AppColors.grey700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  (target.targetDescription ?? '').isNotEmpty
                      ? target.targetDescription!
                      : '—',
                  style: AppTypography.b5Regular.copyWith(
                    color: AppColors.grey600,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 14),
                Text(
                  'Remarks',
                  style: AppTypography.b5Medium.copyWith(
                    color: AppColors.grey700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  (target.targetRemarks ?? '').isNotEmpty
                      ? target.targetRemarks!
                      : '—',
                  style: AppTypography.b5Regular.copyWith(
                    color: AppColors.grey600,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetPieChart extends StatelessWidget {
  final String percentLabel;
  final double completed;
  final double remaining;

  const _TargetPieChart({
    required this.percentLabel,
    required this.completed,
    required this.remaining,
  });

  @override
  Widget build(BuildContext context) {
    final sections = <PieChartSectionData>[
      if (completed > 0)
        PieChartSectionData(
          value: completed,
          color: AppColors.primary400,
          radius: 30,
          title: '',
        ),
      if (remaining > 0)
        PieChartSectionData(
          value: remaining,
          color: AppColors.grey200,
          radius: 30,
          title: '',
        ),
    ];

    // If both are zero, show an empty grey chart.
    if (sections.isEmpty) {
      sections.add(
        PieChartSectionData(
          value: 1,
          color: AppColors.grey200,
          radius: 30,
          title: '',
        ),
      );
    }

    return SizedBox(
      width: 130,
      height: 130,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: sections,
              sectionsSpace: 0,
              startDegreeOffset: 270,
              centerSpaceRadius: 34,
            ),
          ),
          Text(
            percentLabel,
            style: AppTypography.b5Bold.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
