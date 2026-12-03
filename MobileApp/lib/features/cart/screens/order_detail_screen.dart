import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/order_model.dart';
import '../../../domain/product/product_provider.dart';
import '../../../domain/services/location_service.dart';
import '../../../domain/user/user_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/extension/list_utility.dart';
import '../../../utils/get_it_instance.dart';
import '../../../utils/product_image_url.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/appbars/common_app_bar.dart';

class OrderDetailScreen extends ConsumerWidget {
  final OrderModel order;

  const OrderDetailScreen({super.key, required this.order});

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  static String _formatDateTime(DateTime date) {
    return '${_formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsState = ref.watch(productsProvider);
    final products = productsState.products;
    final userState = ref.watch(userProvider);
    final events = userState.events;

    final eventName =
        order.orderType == OrderType.eventOrder &&
            order.eventId != null &&
            order.eventId!.isNotEmpty
        ? events.firstWhereOrNull((e) => e.eventId == order.eventId)?.eventName
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar.getAppBar(context),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ResponsiveContent(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Text(
                      'Home',
                      style: AppTypography.b5Regular.copyWith(
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  Text(
                    ' > ',
                    style: AppTypography.b5Regular.copyWith(
                      color: AppColors.text,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Text(
                      'Order History',
                      style: AppTypography.b5Regular.copyWith(
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  Text(
                    ' > ',
                    style: AppTypography.b5Regular.copyWith(
                      color: AppColors.text,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      order.orderNumber.isNotEmpty
                          ? order.orderNumber
                          : 'Order Details',
                      style: AppTypography.b5Regular.copyWith(
                        color: AppColors.text,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            sliver: SliverToBoxAdapter(
              child: ResponsiveContent(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppCardDecoration.padding),
                  decoration: AppCardDecoration.decoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order Summary',
                        style: AppTypography.h5Bold.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _DetailRow(
                        label: 'Order Number',
                        value: order.orderNumber.isNotEmpty
                            ? order.orderNumber
                            : '—',
                      ),
                      _DetailRow(
                        label: 'Date',
                        value: _formatDateTime(order.orderDate),
                      ),
                      _DetailRow(label: 'Type', value: order.orderType.name),
                      _DetailRow(
                        label: 'Status',
                        value: _statusLabel(order.orderStatus),
                      ),
                      if (order.orderNotes != null &&
                          order.orderNotes!.isNotEmpty)
                        _DetailRow(label: 'Notes', value: order.orderNotes!),
                      if (eventName != null)
                        _DetailRow(label: 'Event', value: eventName),
                      if (order.orderType == OrderType.visitOrder &&
                          order.latitude != null &&
                          order.longitude != null)
                        _VisitOrderAddress(
                          latitude: order.latitude!,
                          longitude: order.longitude!,
                        ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      if (order.subtotal != null) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal',
                              style: AppTypography.b5Regular.copyWith(
                                color: AppColors.grey700,
                              ),
                            ),
                            Text(
                              '₹ ${order.subtotal!.toStringAsFixed(0)}',
                              style: AppTypography.b5Regular.copyWith(
                                color: AppColors.grey700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (order.discountTotal != null &&
                          order.discountTotal! > 0) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                order.appliedOffer != null
                                    ? 'Discount (${order.appliedOffer!.title})'
                                    : 'Discount',
                                style: AppTypography.b5Regular.copyWith(
                                  color: AppColors.success,
                                ),
                              ),
                            ),
                            Text(
                              '− ₹ ${order.discountTotal!.toStringAsFixed(0)}',
                              style: AppTypography.b5Regular.copyWith(
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: AppTypography.b4Bold.copyWith(
                              color: AppColors.primary,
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
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ResponsiveContent(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Text(
                'Items (${order.orderItems.length})',
                style: AppTypography.b4Bold.copyWith(color: AppColors.text),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = order.orderItems[index];
                final product = products.firstWhereOrNull(
                  (p) => p.productId == item.productId,
                );
                final imageUrl =
                    product != null &&
                        product.imageUrls != null &&
                        product.imageUrls!.isNotEmpty
                    ? productImageUrl(product.imageUrls!.first)
                    : null;
                final name =
                    item.modelNo ??
                    product?.modelNo ??
                    (item.productId.length > 8
                        ? 'Product ${item.productId.substring(0, 8)}...'
                        : 'Product');
                final linePrice =
                    item.finalPrice ?? (item.price * item.quantity);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(
                      AppCardDecoration.paddingCompact,
                    ),
                    decoration: AppCardDecoration.decoration(),
                    child: _OrderItemWidget(
                      imageUrl: imageUrl,
                      name: name,
                      quantity: item.quantity,
                      price: item.price,
                      lineTotal: linePrice,
                      discount: item.discount,
                    ),
                  ),
                );
              }, childCount: order.orderItems.length),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppTypography.b5Regular.copyWith(color: AppColors.grey500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.b5Medium.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemWidget extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final int quantity;
  final double price;
  final double lineTotal;
  final double? discount;

  const _OrderItemWidget({
    this.imageUrl,
    required this.name,
    required this.quantity,
    required this.price,
    required this.lineTotal,
    this.discount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: AppColors.grey100,
            image: imageUrl != null
                ? DecorationImage(
                    image: NetworkImage(imageUrl!),
                    fit: BoxFit.contain,
                  )
                : null,
          ),
          child: imageUrl == null
              ? const Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColors.grey400,
                )
              : null,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTypography.b5Medium.copyWith(
                  color: AppColors.primary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Qty: $quantity × ₹ ${price.toStringAsFixed(0)}',
                    style: AppTypography.b5Regular.copyWith(
                      color: AppColors.grey700,
                    ),
                  ),
                  Text(
                    '₹ ${lineTotal.toStringAsFixed(0)}',
                    style: AppTypography.b5Bold.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              if (discount != null && discount! > 0) ...[
                const SizedBox(height: 4),
                Text(
                  'Discount − ₹ ${discount!.toStringAsFixed(0)}',
                  style: AppTypography.c1Regular.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _VisitOrderAddress extends StatefulWidget {
  final double latitude;
  final double longitude;

  const _VisitOrderAddress({required this.latitude, required this.longitude});

  @override
  State<_VisitOrderAddress> createState() => _VisitOrderAddressState();
}

class _VisitOrderAddressState extends State<_VisitOrderAddress> {
  String? _address;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchAddress();
  }

  Future<void> _fetchAddress() async {
    final locationService = getIt.get<LocationService>();
    final address = await locationService.addressFromLocation(
      widget.latitude,
      widget.longitude,
    );
    if (mounted) {
      setState(() {
        _address = address.isEmpty ? 'Unable to load address' : address;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: Text(
                'Location',
                style: AppTypography.b5Regular.copyWith(
                  color: AppColors.grey500,
                ),
              ),
            ),
            Expanded(
              child: Text(
                'Loading...',
                style: AppTypography.b5Regular.copyWith(
                  color: AppColors.grey500,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return _DetailRow(label: 'Location', value: _address ?? '—');
  }
}
