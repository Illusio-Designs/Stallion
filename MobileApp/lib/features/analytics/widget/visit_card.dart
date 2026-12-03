import 'package:flutter/material.dart';

import '../../../data/models/order_model.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/buttons/circle_icon_button.dart';
import '../../../widgets/order_status_chip.dart';

class VisitCard extends StatelessWidget {
  final int index;
  final OrderModel order;
  final String clientName;

  const VisitCard({
    super.key,
    required this.index,
    required this.order,
    required this.clientName,
  });

  @override
  Widget build(BuildContext context) {
    final title = order.orderNumber.isNotEmpty
        ? order.orderNumber
        : order.orderId;
    final notes = (order.orderNotes == null || order.orderNotes!.trim().isEmpty)
        ? '-'
        : order.orderNotes!.trim();
    return AppCard(
      padding: const EdgeInsets.all(AppCardDecoration.paddingCompact),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '$index.',
                style: AppTypography.b5Medium.copyWith(
                  color: AppColors.grey700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.b5Medium.copyWith(
                    color: AppColors.grey900,
                  ),
                ),
              ),
              OrderStatusChip(status: order.orderStatus),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            clientName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.b5Regular.copyWith(color: AppColors.grey800),
          ),
          const SizedBox(height: 4),
          Text(
            order.orderType.name,
            style: AppTypography.c1Regular.copyWith(color: AppColors.grey600),
          ),
          const SizedBox(height: 4),
          Text(
            notes,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.c1Regular.copyWith(color: AppColors.grey500),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CircularIconButton(
                iconData: Icons.visibility_outlined,
                onPressed: () {
                  RouterHelper.push(
                    context,
                    AppRoutes.orderDetail.name,
                    extra: order,
                  );
                },
                backgroundColor: Colors.transparent,
                borderColor: Colors.transparent,
                iconColor: AppColors.primary,
                size: 28,
                rightPadding: 0,
              ),
              const SizedBox(width: 8),
              CircularIconButton(
                iconData: Icons.edit_outlined,
                onPressed: () {},
                backgroundColor: Colors.transparent,
                borderColor: Colors.transparent,
                iconColor: AppColors.primary,
                size: 28,
                rightPadding: 0,
              ),
              const SizedBox(width: 8),
              CircularIconButton(
                iconData: Icons.delete_outline,
                onPressed: () {},
                backgroundColor: Colors.transparent,
                borderColor: Colors.transparent,
                iconColor: const Color(0xFFDC2626),
                size: 28,
                rightPadding: 0,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
