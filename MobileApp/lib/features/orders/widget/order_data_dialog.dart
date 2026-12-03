import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/order_model.dart';
import '../../../data/models/party_model.dart';
import '../../../data/models/product_model.dart';
import '../../../domain/parties/party_provider.dart';
import '../../../domain/product/product_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/extension/list_utility.dart';
import '../../../widgets/order_status_chip.dart';

class OrderDataDialog extends ConsumerWidget {
  final OrderModel order;

  const OrderDataDialog({super.key, required this.order});

  // ── Public API ──────────────────────────────────────────────────────────────

  static Future<void> show(BuildContext context, {required OrderModel order}) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => OrderDataDialog(order: order),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  String _partyName(List<PartyModel> parties) {
    if (order.partyId == null) return 'N/A';
    return parties
            .firstWhereOrNull((p) => p.partyId == order.partyId)
            ?.partyName ??
        'N/A';
  }

  String _productName(List<ProductModel> products, String productId) {
    return products
            .firstWhereOrNull((p) => p.productId == productId)
            ?.modelNo ??
        productId;
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parties = ref.watch(partyProvider).parties;
    final products = ref.watch(productsProvider).products;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ────────────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              color: AppColors.primary,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Order Details',
                      style: AppTypography.b4Bold.copyWith(
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(
                      Icons.close,
                      color: AppColors.textOnPrimary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            // ── Body ──────────────────────────────────────────────────────────
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      label: 'Order ID',
                      value: order.orderNumber.isNotEmpty
                          ? order.orderNumber
                          : order.orderId,
                    ),
                    _InfoRow(label: 'Order Type', value: order.orderType.name),
                    _InfoRow(label: 'Party Name', value: _partyName(parties)),
                    _InfoRow(
                      label: 'Status',
                      isExpanded: false,
                      valueWidget: OrderStatusChip(status: order.orderStatus),
                    ),
                    _InfoRow(
                      label: 'Total Value',
                      value: '₹${order.orderTotal.toStringAsFixed(0)}',
                      valueStyle: AppTypography.b5Bold.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    if (order.discountTotal != null && order.discountTotal! > 0)
                      _InfoRow(
                        label: order.appliedOffer != null
                            ? 'Discount (${order.appliedOffer!.title})'
                            : 'Discount',
                        value: '− ₹${order.discountTotal!.toStringAsFixed(0)}',
                        valueStyle: AppTypography.b5Medium.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    if (order.orderNotes != null &&
                        order.orderNotes!.isNotEmpty)
                      _InfoRow(label: 'Notes', value: order.orderNotes!),

                    const SizedBox(height: 12),

                    // ── Order items ───────────────────────────────────────────
                    Text(
                      'Order Items',
                      style: AppTypography.b5Bold.copyWith(
                        color: AppColors.grey700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (order.orderItems.isEmpty)
                      Text(
                        'No items.',
                        style: AppTypography.c1Regular.copyWith(
                          color: AppColors.grey500,
                        ),
                      )
                    else
                      ...order.orderItems.map(
                        (item) => _OrderItemRow(
                          item: item,
                          productName: _productName(products, item.productId),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // ── Footer ────────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primary50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Close',
                    style: AppTypography.b5Medium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Info row ─────────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? valueWidget;
  final TextStyle? valueStyle;

  /// When false the value widget is NOT wrapped in [Expanded], letting it
  /// shrink-wrap (useful for chips / badges that should not stretch).
  final bool isExpanded;

  const _InfoRow({
    required this.label,
    this.value,
    this.valueWidget,
    this.valueStyle,
    this.isExpanded = true,
  }) : assert(value != null || valueWidget != null);

  @override
  Widget build(BuildContext context) {
    final content =
        valueWidget ??
        Text(
          value!,
          style:
              valueStyle ??
              AppTypography.c1Medium.copyWith(color: AppColors.grey900),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AppTypography.c1Medium.copyWith(color: AppColors.grey500),
            ),
          ),
          const SizedBox(width: 8),
          isExpanded ? Expanded(child: content) : content,
        ],
      ),
    );
  }
}

// ─── Order item row ───────────────────────────────────────────────────────────

class _OrderItemRow extends StatelessWidget {
  final OrderItemModel item;
  final String productName;

  const _OrderItemRow({required this.item, required this.productName});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              productName,
              style: AppTypography.c1Medium.copyWith(color: AppColors.grey800),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Qty: ${item.quantity}',
            style: AppTypography.c1Regular.copyWith(color: AppColors.grey600),
          ),
          const SizedBox(width: 8),
          Text(
            '₹${item.price.toStringAsFixed(0)}',
            style: AppTypography.c1Bold.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
