import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/order_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/salesman_target.dart';
import '../../../domain/checkins/checkin_provider.dart';
import '../../../domain/order/order_provider.dart';
import '../../../domain/parties/party_provider.dart';
import '../../../domain/product/product_provider.dart';
import '../../../domain/target/target_provider.dart';
import '../../../domain/user/user_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/logger.dart';
import '../../../utils/product_image_url.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/snackbar/custom_snackbar.dart';
import '../../../widgets/stat_card.dart';
import '../widgets/dashboard_kpi_grid.dart';
import '../widgets/orders_table.dart';
import '../widgets/quick_actions_section.dart';

class DistributorHomeScreen extends StatefulHookConsumerWidget {
  const DistributorHomeScreen({super.key});

  @override
  ConsumerState<DistributorHomeScreen> createState() =>
      _DistributorHomeScreenState();
}

class _DistributorHomeScreenState extends ConsumerState<DistributorHomeScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final salesmanId = ref.read(userProvider).salesman?.salesmanId ?? '';
      if (salesmanId.isNotEmpty) {
        ref.read(targetProvider.notifier).loadTargets(salesmanId);
        ref.read(checkinProvider.notifier).loadCheckins(salesmanId);
      }
      ref.read(orderProvider.notifier).loadOrders();
      ref.read(productsProvider.notifier).getProducts(null);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final targetState = ref.watch(targetProvider);
    final orderState = ref.watch(orderProvider);
    final checkinState = ref.watch(checkinProvider);
    final partyState = ref.watch(partyProvider);
    final productState = ref.watch(productsProvider);
    final userState = ref.watch(userProvider);
    final targets = targetState.targets;
    final orders = orderState.orders;
    final checkins = checkinState.checkins;

    final sortedTargets = List<SalesmanTargetModel>.from(targets);
    sortedTargets.sort((a, b) {
      int rank(SalesmanTargetStatus status) {
        switch (status) {
          case SalesmanTargetStatus.pending:
            return 0;
          case SalesmanTargetStatus.completed:
            return 1;
          case SalesmanTargetStatus.cancelled:
            return 2;
        }
      }

      return rank(a.targetStatus).compareTo(rank(b.targetStatus));
    });

    final now = DateTime.now();
    final monthOrders = orders
        .where(
          (o) => o.orderDate.month == now.month && o.orderDate.year == now.year,
        )
        .toList();
    final totalSales = monthOrders.fold<double>(
      0,
      (sum, o) => sum + o.orderTotal,
    );
    final totalOrders = orders.length;
    final activeClients = <String>{
      ...orders.map((o) => o.partyId).whereType<String>(),
      ...orders.map((o) => o.distributorId).whereType<String>(),
      ...checkins.map((c) => c.partyId),
    }.length;
    final pendingPayments = orders
        .where((o) => o.orderStatus == OrderStatus.pending)
        .fold<double>(0, (sum, o) => sum + o.orderTotal);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome ${userState.currentUser?.fullName ?? 'Distributor'}',
              style: AppTypography.b4Medium.copyWith(color: AppColors.text),
            ),
            const SizedBox(height: 12),
            DashboardKpiGrid(
              children: [
                StatCard(
                  title: 'Total Sales (This Month)',
                  value: '₹${totalSales.toStringAsFixed(0)}',
                ),
                StatCard(title: 'Total Orders', value: '$totalOrders Orders'),
                StatCard(title: 'Active Clients', value: '$activeClients'),
                StatCard(
                  title: 'Pending Payments',
                  value: '₹${pendingPayments.toStringAsFixed(0)}',
                ),
              ],
            ),
            const SizedBox(height: 12),
            QuickActionsSection(
              actions: [
                QuickActionItem(
                  icon: Icons.shopping_cart_outlined,
                  label: 'View All Orders',
                  desc: 'All orders',
                  primary: true,
                  onTap: () => RouterHelper.push(
                    context,
                    AppRoutes.ordersDashboard.name,
                  ),
                ),
                QuickActionItem(
                  icon: Icons.bar_chart_rounded,
                  label: 'View Report',
                  desc: 'Sales analytics',
                  onTap: () =>
                      RouterHelper.push(context, AppRoutes.analytics.name),
                ),
                QuickActionItem(
                  icon: Icons.local_offer_outlined,
                  label: 'Create Offer',
                  desc: 'Coming soon',
                  onTap: () {
                    CustomSnackBar.showSnack(
                      snackBarType: SnackBarType.warring,
                      message: 'Offers — coming soon',
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            _TopSellingProductsSection(
              orders: orders,
              products: productState.products,
              title: 'Top Selling Products',
            ),
            const SizedBox(height: 12),
            _TopSellingProductsSection(
              isInventory: true,
              orders: orders,
              products: productState.products,
              title: 'Inventory Alerts',
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Order Overview',
              child: orders.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        orderState.isLoading
                            ? 'Loading...'
                            : 'No orders found.',
                        style: AppTypography.b5Regular.copyWith(
                          color: AppColors.grey600,
                        ),
                      ),
                    )
                  : OrdersTable(orders: orders, parties: partyState.parties),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(title: title, child: child);
  }
}

class _TopSellingProductsSection extends StatelessWidget {
  final List<OrderModel> orders;
  final List<ProductModel> products;
  final String title;
  final bool isInventory;

  const _TopSellingProductsSection({
    required this.orders,
    required this.products,
    required this.title,
    this.isInventory = false,
  });

  @override
  Widget build(BuildContext context) {
    final soldUnitsByProduct = <String, int>{};
    for (final order in orders) {
      for (final item in order.orderItems) {
        soldUnitsByProduct.update(
          item.productId,
          (value) => value + item.quantity,
          ifAbsent: () => item.quantity,
        );
      }
    }

    final sorted = soldUnitsByProduct.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topEntries = sorted.take(3).toList();

    if (topEntries.isEmpty) {
      return _SectionCard(
        title: title,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'No product sales found.',
            style: AppTypography.b5Regular.copyWith(color: AppColors.grey600),
          ),
        ),
      );
    }
    return _SectionCard(
      title: title,
      child: Column(
        children: List.generate(topEntries.length, (i) {
          final entry = topEntries[i];
          return Column(
            children: [
              _TopSellingRow(
                productName: productNameFor(entry.key),
                imageUrl: imageUrlFor(entry.key),
                units: entry.value,
                isInventory: isInventory,
                index: i,
              ),
              if (i != topEntries.length - 1)
                const Divider(height: 20, color: AppColors.grey200),
            ],
          );
        }),
      ),
    );
  }

  String? imageUrlFor(String productId) {
    final index = products.indexWhere((p) => p.productId == productId);
    final product = index == -1 ? null : products[index];
    if (product == null ||
        product.imageUrls == null ||
        product.imageUrls!.isEmpty) {
      return null;
    }
    final raw = product.imageUrls!.first;
    logger.d('raw: $raw');
    return productImageUrl(raw);
  }

  String productNameFor(String productId) {
    final index = products.indexWhere((p) => p.productId == productId);
    final product = index == -1 ? null : products[index];
    if (product == null) return 'Unknown Product';
    return product.modelNo.toString();
  }
}

class _TopSellingRow extends StatelessWidget {
  final String productName;
  final String? imageUrl;
  final int units;
  final bool isInventory;
  final int index;
  const _TopSellingRow({
    required this.productName,
    required this.imageUrl,
    required this.units,
    required this.isInventory,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (isInventory)
          Chip(
            label: Text(index % 2 == 0 ? 'Low Stock' : 'Out of Stock'),
            backgroundColor: index % 2 == 0
                ? const Color(0xFFF8EDC2)
                : const Color(0xFFF75F5F),
            labelStyle: AppTypography.c1Regular.copyWith(
              color: index % 2 == 0 ? const Color(0xFF7A5D00) : Colors.white,
            ),
            side: BorderSide.none,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide.none,
            ),
          ),
        const SizedBox(width: 8),
        SizedBox(
          width: 46,
          height: 24,
          child: imageUrl == null
              ? const Icon(Icons.image_not_supported_outlined, size: 20)
              : Image.network(
                  imageUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image_not_supported_outlined, size: 20),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            productName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.b5Regular.copyWith(color: AppColors.grey900),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$units Units',
          style: AppTypography.c1Regular.copyWith(color: AppColors.grey500),
        ),
      ],
    );
  }
}
