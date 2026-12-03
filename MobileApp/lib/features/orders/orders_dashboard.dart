import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/models/order_model.dart';
import '../../data/models/party_model.dart';
import '../../domain/order/order_provider.dart';
import '../../domain/parties/party_provider.dart';
import '../../routes/router_helper.dart';
import '../../routes/routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/app_card.dart';
import '../../widgets/appbars/common_app_bar.dart';
import '../../widgets/buttons/circle_icon_button.dart';
import '../../widgets/order_status_chip.dart';
import '../../widgets/scrollable_data_table_host.dart';
import '../../widgets/stat_card.dart';
import '../home/widgets/dashboard_kpi_grid.dart';
import 'widget/order_data_dialog.dart';

// ─── Filter tab definition ───────────────────────────────────────────────────

class _FilterTab {
  final String label;
  final OrderStatus? status;
  const _FilterTab(this.label, this.status);
}

const _filterTabs = [
  _FilterTab('All', null),
  _FilterTab('Pending', OrderStatus.pending),
  _FilterTab('Processing', OrderStatus.processed),
  _FilterTab('Hold by Trey', OrderStatus.holdByTray),
  _FilterTab('Partial Dispatch', OrderStatus.partiallyDispatched),
  _FilterTab('Dispatched', OrderStatus.dispatched),
  _FilterTab('Completed', OrderStatus.completed),
  _FilterTab('Cancelled', OrderStatus.cancelled),
];

// ─── Screen ──────────────────────────────────────────────────────────────────

class OrdersDashboard extends ConsumerStatefulWidget {
  final bool embedded;

  const OrdersDashboard({super.key, this.embedded = false});

  @override
  ConsumerState<OrdersDashboard> createState() => _OrdersDashboardState();
}

class _OrdersDashboardState extends ConsumerState<OrdersDashboard> {
  int _selectedTab = 0;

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
    final parties = ref.watch(partyProvider).parties;
    final orders = orderState.orders;
    // Stats
    final totalOrders = orders.length;
    final pendingOrders = orders
        .where((o) => o.orderStatus == OrderStatus.pending)
        .length;
    final completedOrders = orders
        .where((o) => o.orderStatus == OrderStatus.completed)
        .length;
    final totalRevenue = orders.fold<double>(0, (s, o) => s + o.orderTotal);

    // Filtered list
    final selectedStatus = _filterTabs[_selectedTab].status;
    final filtered = selectedStatus == null
        ? orders
        : orders.where((o) => o.orderStatus == selectedStatus).toList();

    final body = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      child: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Stat cards ──────────────────────────────────────────────────
            DashboardKpiGrid(
              children: [
                StatCard(title: 'Total Orders', value: '$totalOrders Orders'),
                StatCard(
                  title: 'Pending Orders',
                  value: '$pendingOrders',
                  accent: const Color(0xFFD97706),
                ),
                StatCard(
                  title: 'Completed Orders',
                  value: '$completedOrders',
                  accent: const Color(0xFF059669),
                ),
                StatCard(
                  title: 'Total Revenue',
                  value: '₹${_fmt(totalRevenue)}',
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Filter tabs ──────────────────────────────────────────────────
            Container(
              decoration: AppCardDecoration.decoration(),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                child: Row(
                  children: List.generate(_filterTabs.length, (i) {
                    final active = i == _selectedTab;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedTab = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _filterTabs[i].label,
                          style: AppTypography.c1Medium.copyWith(
                            color: active
                                ? AppColors.textOnPrimary
                                : AppColors.grey600,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Orders table ─────────────────────────────────────────────────
            _OrdersSection(
              orders: filtered,
              parties: parties,
              isLoading: orderState.isLoading,
              errorMessage: orderState.errorMessage,
            ),
          ],
        ),
      ),
    );

    if (widget.embedded) {
      return Stack(
        children: [
          body,
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              heroTag: 'orders_dashboard_shop_fab',
              onPressed: () {
                RouterHelper.go(context, AppRoutes.shop.name);
              },
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add, color: AppColors.textOnPrimary),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar.getAppBar(context),
      floatingActionButton: FloatingActionButton(
        heroTag: 'orders_dashboard_shop_fab',
        onPressed: () {
          RouterHelper.go(context, AppRoutes.shop.name);
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.textOnPrimary),
      ),
      body: body,
    );
  }

  static String _fmt(double v) =>
      v >= 1000 ? v.toStringAsFixed(0) : v.toStringAsFixed(0);
}

// ─── Stat card ────────────────────────────────────────────────────────────────

// ─── Orders section (table + empty/loading states) ───────────────────────────

class _OrdersSection extends StatelessWidget {
  final List<OrderModel> orders;
  final List<PartyModel> parties;
  final bool isLoading;
  final String? errorMessage;

  const _OrdersSection({
    required this.orders,
    required this.parties,
    required this.isLoading,
    required this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: AppCardDecoration.decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Overview',
            style: AppTypography.b4Bold.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 10),
          if (isLoading && orders.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (errorMessage != null && orders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  errorMessage!,
                  style: AppTypography.b5Regular.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
              ),
            )
          else if (orders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No orders found.',
                  style: AppTypography.b5Regular.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
              ),
            )
          else
            _OrdersTable(orders: orders, parties: parties),
        ],
      ),
    );
  }
}

// ─── Orders table ─────────────────────────────────────────────────────────────

class _OrdersTable extends StatelessWidget {
  final List<OrderModel> orders;
  final List<PartyModel> parties;

  const _OrdersTable({required this.orders, required this.parties});

  static const double _headingH = 38;
  static const double _rowH = 48;

  String _partyName(String? id) {
    if (id == null) return 'N/A';
    try {
      return parties.firstWhere((p) => p.partyId == id).partyName;
    } catch (_) {
      return 'N/A';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tableHeight = _headingH + orders.length * _rowH + 2;

    return ScrollableDataTableHost(
      height: tableHeight,
      minWidth: 820,
      child: DataTable2(
        isHorizontalScrollBarVisible: false,
        isVerticalScrollBarVisible: false,
        headingRowHeight: _headingH,
        dataRowHeight: _rowH,
        columnSpacing: 10,
        horizontalMargin: 8,
        headingTextStyle: AppTypography.c1Bold.copyWith(
          color: AppColors.grey600,
        ),
        dataTextStyle: AppTypography.c1Regular.copyWith(
          color: AppColors.grey900,
        ),
        columns: const [
          DataColumn2(label: Text('SR NO'), fixedWidth: 50),
          DataColumn2(label: Text('ORDER ID'), size: ColumnSize.M),
          DataColumn2(label: Text('ORDER TYPE'), size: ColumnSize.S),
          DataColumn2(label: Text('PARTY NAME'), size: ColumnSize.L),
          DataColumn2(label: Text('PRODUCTS'), fixedWidth: 76),
          DataColumn2(label: Text('QTY'), fixedWidth: 52),
          DataColumn2(label: Text('STATUS'), size: ColumnSize.S),
          DataColumn2(label: Text('VALUE'), fixedWidth: 80),
          DataColumn2(label: Text('ACTION'), fixedWidth: 100),
        ],
        rows: List.generate(orders.length, (i) {
          final o = orders[i];
          final totalQty = o.orderItems.fold<int>(
            0,
            (s, it) => s + it.quantity,
          );
          return DataRow(
            cells: [
              DataCell(Text('${i + 1}')),
              DataCell(
                Text(o.orderNumber.isNotEmpty ? o.orderNumber : o.orderId),
              ),
              DataCell(Text(o.orderType.name)),
              DataCell(Text(_partyName(o.partyId))),
              DataCell(Text('${o.orderItems.length} Items')),
              DataCell(Text('$totalQty')),
              DataCell(OrderStatusChip(status: o.orderStatus)),
              DataCell(Text('₹${o.orderTotal.toStringAsFixed(0)}')),
              DataCell(
                CircularIconButton(
                  iconData: Icons.visibility_outlined,
                  iconColor: AppColors.primary,
                  size: 30,
                  rightPadding: 0,
                  backgroundColor: Colors.transparent,
                  borderColor: Colors.transparent,
                  onPressed: () {
                    OrderDataDialog.show(context, order: o);
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

