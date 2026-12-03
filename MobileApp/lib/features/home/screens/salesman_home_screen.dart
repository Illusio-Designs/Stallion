import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/order_model.dart';
import '../../../data/models/salesman_target.dart';
import '../../../domain/checkins/checkin_provider.dart';
import '../../../domain/order/order_provider.dart';
import '../../../domain/parties/party_provider.dart';
import '../../../domain/target/target_provider.dart';
import '../../../domain/user/user_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/extension/date_utility.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/scrollable_data_table_host.dart';
import '../../../widgets/stat_card.dart';
import '../widgets/dashboard_kpi_grid.dart';
import '../widgets/orders_table.dart';
import '../widgets/quick_actions_section.dart';

class SalesmanHomeScreen extends StatefulHookConsumerWidget {
  const SalesmanHomeScreen({super.key});

  @override
  ConsumerState<SalesmanHomeScreen> createState() => _SalesmanHomeScreenState();
}

class _SalesmanHomeScreenState extends ConsumerState<SalesmanHomeScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final salesmanId = ref.read(userProvider).salesman?.salesmanId ?? '';
      if (salesmanId.isNotEmpty) {
        ref.read(targetProvider.notifier).loadTargets(salesmanId);
        ref.read(checkinProvider.notifier).loadCheckins(salesmanId);
      }
      ref.read(orderProvider.notifier).loadOrders();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final targetState = ref.watch(targetProvider);
    final orderState = ref.watch(orderProvider);
    final checkinState = ref.watch(checkinProvider);
    final parties = ref.watch(partyProvider).parties;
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

    final isLoading =
        orderState.isLoading &&
        targetState.targets.isEmpty &&
        targetState.errorMessage.isEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome ${userState.currentUser?.fullName ?? 'Salesman'}',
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
                  icon: Icons.location_on_outlined,
                  label: 'Add Visit',
                  desc: 'Log a party visit',
                  primary: true,
                  onTap: () =>
                      RouterHelper.push(context, AppRoutes.checkinAdd.name),
                ),
                QuickActionItem(
                  icon: Icons.shopping_bag_outlined,
                  label: 'My Orders',
                  desc: 'View your orders',
                  onTap: () => RouterHelper.push(
                    context,
                    AppRoutes.ordersDashboard.name,
                  ),
                ),
                QuickActionItem(
                  icon: Icons.bar_chart_rounded,
                  label: 'View Report',
                  desc: 'Targets & analytics',
                  onTap: () =>
                      RouterHelper.push(context, AppRoutes.analytics.name),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'My Targets',
              child: sortedTargets.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        isLoading ? 'Loading...' : 'No targets found.',
                        style: AppTypography.b5Regular.copyWith(
                          color: AppColors.grey600,
                        ),
                      ),
                    )
                  : _TargetsTable(targets: sortedTargets),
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
                  : OrdersTable(orders: orders, parties: parties),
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

class _TargetsTable extends StatelessWidget {
  final List<SalesmanTargetModel> targets;
  const _TargetsTable({required this.targets});

  static const double _headingH = 36;
  static const double _rowH = 40;

  @override
  Widget build(BuildContext context) {
    final tableHeight = _headingH + targets.length * _rowH + 2;
    return ScrollableDataTableHost(
      height: tableHeight,
      minWidth: 760,
      child: DataTable2(
        isHorizontalScrollBarVisible: false,
        isVerticalScrollBarVisible: false,
        headingRowHeight: _headingH,
        dataRowHeight: _rowH,
        columnSpacing: 12,
        horizontalMargin: 8,
        columns: const [
          DataColumn2(label: Text('TARGET AMOUNT'), size: ColumnSize.S),
          DataColumn2(label: Text('START DATE'), size: ColumnSize.S),
          DataColumn2(label: Text('END DATE'), size: ColumnSize.S),
          DataColumn2(label: Text('ORDER TYPE'), size: ColumnSize.S),
          DataColumn2(label: Text('STATUS'), size: ColumnSize.S),
          DataColumn2(label: Text('DESCRIPTION'), size: ColumnSize.L),
          DataColumn2(label: Text('REMARKS'), size: ColumnSize.M),
        ],
        rows: targets
            .map(
              (t) => DataRow(
                cells: [
                  DataCell(Text('₹${t.targetAmount.toStringAsFixed(0)}')),
                  DataCell(Text(t.startDate.convertToDisplay())),
                  DataCell(Text(t.endDate.convertToDisplay())),
                  DataCell(Text(t.orderType?.name ?? 'Overall')),
                  DataCell(
                    _TargetStatusChip(text: t.targetStatus.name.toUpperCase()),
                  ),
                  DataCell(Text(t.targetDescription ?? '-')),
                  DataCell(Text(t.targetRemarks ?? '-')),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}

class _TargetStatusChip extends StatelessWidget {
  final String text;
  const _TargetStatusChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF8EDC2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: AppTypography.c1Medium.copyWith(color: const Color(0xFF7A5D00)),
      ),
    );
  }
}
