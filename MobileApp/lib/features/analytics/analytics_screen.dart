import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../constants/user_roles.dart';
import '../../data/models/order_model.dart';
import '../../data/models/party_model.dart';
import '../../data/models/salesman_checkins.dart';
import '../../data/models/salesman_target.dart';
import '../../domain/checkins/checkin_provider.dart';
import '../../domain/order/order_provider.dart';
import '../../domain/parties/party_provider.dart';
import '../../domain/target/target_provider.dart';
import '../../domain/user/user_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../../utils/extension/list_utility.dart';
import '../../utils/responsive.dart';
import '../../widgets/app_card.dart';
import '../../widgets/appbars/common_app_bar.dart';
import '../../widgets/stat_card.dart';
import '../checkins/widgets/checkin_card.dart';
import '../home/widgets/dashboard_kpi_grid.dart';
import '../home/widgets/salesman_target_card.dart';
import 'widget/visit_card.dart';

/// Analytics & Reports — mirrors IntenseFocus `/dashboard/analytics`
/// (Target Achievement + Visit Report) while keeping role data loading
/// consistent with the rest of the Flutter app.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  static const _tabs = ['Target Achievement', 'Visit Report'];
  int _activeTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderProvider.notifier).loadOrders();
      final salesmanId = ref.read(userProvider).salesman?.salesmanId;
      if (salesmanId != null && salesmanId.isNotEmpty) {
        ref.read(targetProvider.notifier).loadTargets(salesmanId);
        ref.read(checkinProvider.notifier).loadCheckins(salesmanId);
        ref.read(checkinProvider.notifier).loadParties(salesmanId);
      }
    });
  }

  String partyName(List<PartyModel> parties, String? partyId) {
    if (partyId == null) return 'N/A';
    return parties.firstWhereOrNull((p) => p.partyId == partyId)?.partyName ??
        'N/A';
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(userProvider).role;
    final isSalesman = role == UserRoles.salesman;

    final orderState = ref.watch(orderProvider);
    final partyState = ref.watch(partyProvider);
    final targetState = ref.watch(targetProvider);
    final checkinState = ref.watch(checkinProvider);

    final orders = orderState.orders;
    final parties = partyState.parties;
    final targets = targetState.targets;
    final checkins = checkinState.checkins;

    final summary = isSalesman
        ? _targetSummary(targets)
        : _orderSummary(orders);

    final sortedTargets = List<SalesmanTargetModel>.from(targets)
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    final visitCheckins = List<SalesmanCheckInModel>.from(checkins)
      ..sort((a, b) => b.checkInDate.compareTo(a.checkInDate));

    final now = DateTime.now();
    final todaysOrders =
        orders
            .where(
              (o) =>
                  o.orderDate.year == now.year &&
                  o.orderDate.month == now.month &&
                  o.orderDate.day == now.day,
            )
            .toList()
          ..sort((a, b) => b.orderDate.compareTo(a.orderDate));

    // Visit orders not already represented by a check-in (mirrors web merge).
    final linkedOrderIds = {
      for (final c in checkins)
        if (c.orderId != null && c.orderId!.isNotEmpty) c.orderId!,
    };
    final visitOrders =
        orders
            .where(
              (o) =>
                  o.orderType == OrderType.visitOrder &&
                  !linkedOrderIds.contains(o.orderId),
            )
            .toList()
          ..sort((a, b) => b.orderDate.compareTo(a.orderDate));

    final targetsLoading =
        isSalesman &&
        targets.isEmpty &&
        targetState.errorMessage.isEmpty &&
        orderState.isLoading;
    final visitsLoading = isSalesman
        ? (checkins.isEmpty &&
              checkinState.errorMessage.isEmpty &&
              visitOrders.isEmpty &&
              orderState.isLoading)
        : (orderState.isLoading && todaysOrders.isEmpty);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar.getAppBar(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: _AnalyticsTabs(
              tabs: _tabs,
              activeIndex: _activeTab,
              onChanged: (i) => setState(() => _activeTab = i),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              child: ResponsiveContent(
                child: _activeTab == 0
                    ? _TargetAchievementTab(
                        summary: summary,
                        targets: sortedTargets,
                        isLoading: targetsLoading,
                        isSalesman: isSalesman,
                      )
                    : _VisitReportTab(
                        isSalesman: isSalesman,
                        isLoading: visitsLoading,
                        checkins: visitCheckins,
                        visitOrders: visitOrders,
                        todaysOrders: todaysOrders,
                        parties: parties,
                        checkinParties: checkinState.parties,
                        partyName: partyName,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Real salesman targets (web Target Achievement formula).
  _Summary _targetSummary(List<SalesmanTargetModel> targets) {
    final total = targets.fold<double>(0, (s, t) => s + t.targetAmount);
    final achieved = targets.fold<double>(
      0,
      (s, t) => s + (t.completedAmount ?? 0),
    );
    final due = (total - achieved).clamp(0.0, double.infinity).toDouble();
    final pct = total > 0 ? ((achieved / total) * 100).round() : 0;
    return _Summary(total: total, achieved: achieved, due: due, pct: pct);
  }

  /// Existing order-derived metrics for distributor / party.
  _Summary _orderSummary(List<OrderModel> orders) {
    final completedStatuses = {
      OrderStatus.completed,
      OrderStatus.dispatched,
      OrderStatus.partiallyDispatched,
      OrderStatus.processed,
    };
    final dueStatuses = {OrderStatus.pending, OrderStatus.holdByTray};

    final achieved = orders
        .where((o) => completedStatuses.contains(o.orderStatus))
        .fold<double>(0, (sum, o) => sum + o.orderTotal);
    final due = orders
        .where((o) => dueStatuses.contains(o.orderStatus))
        .fold<double>(0, (sum, o) => sum + o.orderTotal);
    final total = achieved + due;
    final pct = total == 0 ? 0 : ((achieved / total) * 100).round();
    return _Summary(total: total, achieved: achieved, due: due, pct: pct);
  }
}

class _Summary {
  final double total;
  final double achieved;
  final double due;
  final int pct;

  const _Summary({
    required this.total,
    required this.achieved,
    required this.due,
    required this.pct,
  });
}

class _AnalyticsTabs extends StatelessWidget {
  final List<String> tabs;
  final int activeIndex;
  final ValueChanged<int> onChanged;

  const _AnalyticsTabs({
    required this.tabs,
    required this.activeIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final active = i == activeIndex;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == tabs.length - 1 ? 0 : 8),
              child: Material(
                color: active ? AppColors.primary : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: () => onChanged(i),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Text(
                      tabs[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.b5Medium.copyWith(
                        color: active
                            ? AppColors.textOnPrimary
                            : AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _TargetAchievementTab extends StatelessWidget {
  final _Summary summary;
  final List<SalesmanTargetModel> targets;
  final bool isLoading;
  final bool isSalesman;

  const _TargetAchievementTab({
    required this.summary,
    required this.targets,
    required this.isLoading,
    required this.isSalesman,
  });

  String _fmt(double amount) => amount.toStringAsFixed(0);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DashboardKpiGrid(
          children: [
            StatCard(title: 'Total Target', value: '₹${_fmt(summary.total)}'),
            StatCard(
              title: 'Achieved',
              value: '₹${_fmt(summary.achieved)}',
              accent: AppColors.success,
            ),
            StatCard(
              title: 'Due',
              value: '₹${_fmt(summary.due)}',
              accent: AppColors.warning,
            ),
            StatCard(title: 'Completed %', value: '${summary.pct}%'),
          ],
        ),
        // Salesman sees the target list (web Target Achievement).
        // Distributor / party keep order-based KPIs only — no salesman target list.
        if (isSalesman) ...[
          const SizedBox(height: 12),
          AppSectionCard(
            title: 'Target Achievement',
            padding: const EdgeInsets.all(12),
            child: isLoading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : targets.isEmpty
                ? const _EmptyState(
                    title: 'No targets found.',
                    subtitle:
                        'Your targets and achievement will show here once created.',
                  )
                : Column(
                    children: List.generate(targets.length, (i) {
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i == targets.length - 1 ? 0 : 10,
                        ),
                        child: SalesmanTargetCard(target: targets[i]),
                      );
                    }),
                  ),
          ),
        ],
      ],
    );
  }
}

class _VisitReportTab extends StatelessWidget {
  final bool isSalesman;
  final bool isLoading;
  final List<SalesmanCheckInModel> checkins;
  final List<OrderModel> visitOrders;
  final List<OrderModel> todaysOrders;
  final List<PartyModel> parties;
  final List<PartyModel> checkinParties;
  final String Function(List<PartyModel>, String?) partyName;

  const _VisitReportTab({
    required this.isSalesman,
    required this.isLoading,
    required this.checkins,
    required this.visitOrders,
    required this.todaysOrders,
    required this.parties,
    required this.checkinParties,
    required this.partyName,
  });

  @override
  Widget build(BuildContext context) {
    if (isSalesman) {
      final hasRows = checkins.isNotEmpty || visitOrders.isNotEmpty;
      return AppSectionCard(
        title: 'Visit Report',
        padding: const EdgeInsets.all(12),
        child: isLoading
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            : !hasRows
            ? const _EmptyState(
                title: 'No visits found.',
                subtitle:
                    'Salesman visit reports (with party and location) will show here.',
              )
            : Column(
                children: [
                  ...List.generate(checkins.length, (i) {
                    final checkin = checkins[i];
                    final party =
                        checkinParties.firstWhereOrNull(
                          (p) => p.partyId == checkin.partyId,
                        ) ??
                        parties.firstWhereOrNull(
                          (p) => p.partyId == checkin.partyId,
                        );
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom:
                            (i == checkins.length - 1 && visitOrders.isEmpty)
                            ? 0
                            : 10,
                      ),
                      child: CheckinCard(checkin: checkin, party: party),
                    );
                  }),
                  ...List.generate(visitOrders.length, (i) {
                    final order = visitOrders[i];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: i == visitOrders.length - 1 ? 0 : 10,
                      ),
                      child: VisitCard(
                        index: checkins.length + i + 1,
                        order: order,
                        clientName: partyName(parties, order.partyId),
                      ),
                    );
                  }),
                ],
              ),
      );
    }

    // Distributor / party — keep existing "today's visits" from orders.
    return AppSectionCard(
      title: "Today's Visit",
      padding: const EdgeInsets.all(12),
      child: isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          : todaysOrders.isEmpty
          ? const _EmptyState(
              title: 'No visits found for today.',
              subtitle: null,
            )
          : Column(
              children: List.generate(todaysOrders.length, (i) {
                final order = todaysOrders[i];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: i == todaysOrders.length - 1 ? 0 : 10,
                  ),
                  child: VisitCard(
                    index: i + 1,
                    order: order,
                    clientName: partyName(parties, order.partyId),
                  ),
                );
              }),
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _EmptyState({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Center(
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.b5Medium.copyWith(color: AppColors.grey600),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: AppTypography.c1Regular.copyWith(
                  color: AppColors.grey500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
