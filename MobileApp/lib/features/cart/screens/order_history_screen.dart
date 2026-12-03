import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/order_model.dart';
import '../../../domain/order/order_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/appbars/common_app_bar.dart';

class OrderHistoryScreen extends StatefulHookConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderProvider.notifier).loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);
    final orders = orderState.orders;
    final isLoading = orderState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar.getAppBar(context),
      body: ResponsiveContent(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  Text(
                    'Order History',
                    style: AppTypography.b5Regular.copyWith(
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
            ),
            if (isLoading && orders.isEmpty)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.text),
                ),
              )
            else if (!isLoading && orders.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.receipt_long_outlined,
                        size: 64,
                        color: AppColors.textSubtle,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No orders yet',
                        style: AppTypography.b3Medium.copyWith(
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your orders will appear here',
                        style: AppTypography.b5Regular.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _OrderCard(
                        order: order,
                        onTap: () {
                          RouterHelper.push(
                            context,
                            AppRoutes.orderDetail.name,
                            extra: order,
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const _OrderCard({required this.order, required this.onTap});

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppCardDecoration.paddingCompact),
        decoration: AppCardDecoration.decoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.orderNumber.isNotEmpty ? order.orderNumber : 'Order',
                  style: AppTypography.b4Bold.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(
                      order.orderStatus,
                    ).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusLabel(order.orderStatus),
                    style: AppTypography.c1Medium.copyWith(
                      color: _statusColor(order.orderStatus),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _formatDate(order.orderDate),
              style: AppTypography.b5Regular.copyWith(color: AppColors.grey600),
            ),
            const SizedBox(height: 4),
            Text(
              order.orderType.name,
              style: AppTypography.b5Regular.copyWith(color: AppColors.grey500),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.orderItems.length} item(s)',
                  style: AppTypography.c1Regular.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (order.discountTotal != null && order.discountTotal! > 0)
                      Text(
                        'Saved ₹ ${order.discountTotal!.toStringAsFixed(0)}',
                        style: AppTypography.c1Regular.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    Text(
                      '₹ ${order.orderTotal.toStringAsFixed(0)}',
                      style: AppTypography.b4Bold.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.grey600;
      case OrderStatus.processed:
        return AppColors.primary400;
      case OrderStatus.dispatched:
      case OrderStatus.partiallyDispatched:
        return Colors.orange;
      case OrderStatus.completed:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
      default:
        return AppColors.grey500;
    }
  }

  static String _statusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.partiallyDispatched:
        return 'Partially Dispatched';
      case OrderStatus.holdByTray:
        return 'Hold by Tray';
      default:
        return status.value[0].toUpperCase() + status.value.substring(1);
    }
  }
}
