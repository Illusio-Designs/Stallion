import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/models/salesman_expense.dart';
import '../../domain/user/user_provider.dart';
import '../../routes/router_helper.dart';
import '../../routes/routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/app_card.dart';
import '../../widgets/appbars/common_app_bar.dart';
import '../../widgets/buttons/circle_icon_button.dart';
import '../../widgets/dialogs/confirmation_dialog.dart';
import '../../widgets/scrollable_data_table_host.dart';
import '../../widgets/snackbar/custom_snackbar.dart';
import '../home/widgets/dashboard_kpi_grid.dart';

// ─── Filter tab ──────────────────────────────────────────────────────────────

class _FilterTab {
  final String label;
  final SalesmanExpenseStatus? status;
  const _FilterTab(this.label, this.status);
}

const _filterTabs = [
  _FilterTab('All', null),
  _FilterTab('Pending', SalesmanExpenseStatus.pending),
  _FilterTab('Approved', SalesmanExpenseStatus.approved),
  _FilterTab('Rejected', SalesmanExpenseStatus.rejected),
];

// ─── Screen ──────────────────────────────────────────────────────────────────

class ExpenseListScreen extends ConsumerStatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  ConsumerState<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends ConsumerState<ExpenseListScreen> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userProvider.notifier).getSalesmanExpenses();
    });
  }

  Future<void> _onDeleteTapped(SalesmanExpenseModel expense) async {
    await ConfirmationDialog.show(
      context: context,
      message:
          'Delete this expense (${_fmtDate(expense.expenseDate)} — ₹${expense.expenseAmount.toStringAsFixed(0)})? It will be removed.',
      primaryButtonText: 'Delete',
      onPrimaryButtonPressed: () async {
        final success = await ref
            .read(userProvider.notifier)
            .deleteSalesmanExpense(expense.id);
        if (!mounted) return;
        CustomSnackBar.showSnack(
          snackBarType: success ? SnackBarType.success : SnackBarType.error,
          message: success
              ? 'Expense deleted'
              : (ref.read(userProvider).errorMessage ?? 'Failed to delete'),
        );
        RouterHelper.pop<void>(context);
      },
      secondaryButtonText: 'Cancel',
      onSecondaryButtonPressed: () {
        RouterHelper.pop<void>(context);
      },
    );
  }

  static String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProvider);
    final expenses = userState.salesmanExpenses;
    final isLoading = userState.isLoading;

    // Stats
    final totalAmount = expenses.fold<double>(0, (s, e) => s + e.expenseAmount);
    final pending = expenses
        .where((e) => e.status == SalesmanExpenseStatus.pending)
        .toList();
    final approved = expenses
        .where((e) => e.status == SalesmanExpenseStatus.approved)
        .toList();
    final rejected = expenses
        .where((e) => e.status == SalesmanExpenseStatus.rejected)
        .toList();
    final approvedAmount = approved.fold<double>(
      0,
      (s, e) => s + e.expenseAmount,
    );

    // Filtered list
    final selectedStatus = _filterTabs[_selectedTab].status;
    final filtered = selectedStatus == null
        ? expenses
        : expenses.where((e) => e.status == selectedStatus).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar.getAppBar(context),
      floatingActionButton: FloatingActionButton(
        onPressed: () => RouterHelper.push(context, AppRoutes.expenseAdd.name),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.textOnPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        child: ResponsiveContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Stat cards ─────────────────────────────────────────────────
              DashboardKpiGrid(
                children: [
                  _ExpenseStatCard(
                    title: 'Total Expenses',
                    primary: '${expenses.length}',
                    subtitle: '₹${totalAmount.toStringAsFixed(0)}',
                    subtitleColor: AppColors.primary,
                  ),
                  _ExpenseStatCard(
                    title: 'Pending',
                    primary: '${pending.length}',
                    subtitle: 'Awaiting Approval',
                    subtitleColor: const Color(0xFFD97706),
                  ),
                  _ExpenseStatCard(
                    title: 'Approved',
                    primary: '${approved.length}',
                    subtitle: '₹${approvedAmount.toStringAsFixed(0)}',
                    subtitleColor: const Color(0xFF059669),
                  ),
                  _ExpenseStatCard(
                    title: 'Rejected',
                    primary: '${rejected.length}',
                    subtitle: 'Need Review',
                    subtitleColor: const Color(0xFFDC2626),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ── Filter tabs ────────────────────────────────────────────────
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
                            horizontal: 14,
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

              // ── Table section ──────────────────────────────────────────────
              _ExpensesSection(
                expenses: filtered,
                isLoading: isLoading,
                onView: (e) => RouterHelper.push(
                  context,
                  AppRoutes.expenseDetail.name,
                  extra: e,
                ),
                onDelete: _onDeleteTapped,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Expense stat card ────────────────────────────────────────────────────────

class _ExpenseStatCard extends StatelessWidget {
  final String title;
  final String primary;
  final String subtitle;
  final Color subtitleColor;

  const _ExpenseStatCard({
    required this.title,
    required this.primary,
    required this.subtitle,
    required this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppCardDecoration.paddingCompact),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.c1Medium.copyWith(color: AppColors.grey500),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              primary,
              style: AppTypography.b4Bold.copyWith(
                color: AppColors.grey900,
                fontSize: 22,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTypography.c1Medium.copyWith(color: subtitleColor),
          ),
        ],
      ),
    );
  }
}

// ─── Table section ────────────────────────────────────────────────────────────

class _ExpensesSection extends StatelessWidget {
  final List<SalesmanExpenseModel> expenses;
  final bool isLoading;
  final void Function(SalesmanExpenseModel) onView;
  final void Function(SalesmanExpenseModel) onDelete;

  const _ExpensesSection({
    required this.expenses,
    required this.isLoading,
    required this.onView,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      title: 'My Expenses',
      padding: const EdgeInsets.all(12),
      child: isLoading && expenses.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          : expenses.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: AppColors.grey300,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No expenses found.',
                      style: AppTypography.b5Regular.copyWith(
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : _ExpensesTable(
              expenses: expenses,
              onView: onView,
              onDelete: onDelete,
            ),
    );
  }
}

// ─── Table ────────────────────────────────────────────────────────────────────

class _ExpensesTable extends StatelessWidget {
  final List<SalesmanExpenseModel> expenses;
  final void Function(SalesmanExpenseModel) onView;
  final void Function(SalesmanExpenseModel) onDelete;

  const _ExpensesTable({
    required this.expenses,
    required this.onView,
    required this.onDelete,
  });

  static const double _headingH = 38;
  static const double _rowH = 48;

  static String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String _typeName(SalesmanExpenseType t) => t.name.toUpperCase();

  @override
  Widget build(BuildContext context) {
    final tableHeight = _headingH + expenses.length * _rowH + 2;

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
          DataColumn2(label: Text('DATE'), size: ColumnSize.S),
          DataColumn2(label: Text('TYPE'), size: ColumnSize.S),
          DataColumn2(label: Text('DESCRIPTION'), size: ColumnSize.L),
          DataColumn2(label: Text('AMOUNT'), size: ColumnSize.S),
          DataColumn2(label: Text('KILOMETERS'), size: ColumnSize.S),
          DataColumn2(label: Text('STATUS'), size: ColumnSize.S),
          DataColumn2(label: Text('REMARKS'), size: ColumnSize.M),
          DataColumn2(label: Text('ACTION'), fixedWidth: 100),
        ],
        rows: List.generate(expenses.length, (i) {
          final e = expenses[i];
          return DataRow(
            cells: [
              DataCell(Text('${i + 1}')),
              DataCell(Text(_fmtDate(e.expenseDate))),
              DataCell(Text(_typeName(e.expenseType))),
              DataCell(
                Text(
                  e.expenseDescription ?? '-',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              DataCell(Text('₹${e.expenseAmount.toStringAsFixed(0)}')),
              DataCell(
                Text(
                  e.expenseType == SalesmanExpenseType.fuel &&
                          e.kilometers != null
                      ? '${e.kilometers!.toStringAsFixed(0)} km'
                      : '-',
                ),
              ),
              DataCell(_ExpenseStatusChip(status: e.status)),
              DataCell(
                Text(
                  e.remarks ?? '-',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularIconButton(
                      onPressed: () => onView(e),
                      iconData: Icons.remove_red_eye_outlined,
                      iconColor: AppColors.primary,
                      size: 30,
                      rightPadding: 0,
                      backgroundColor: Colors.transparent,
                      borderColor: Colors.transparent,
                    ),
                    const SizedBox(width: 10),
                    CircularIconButton(
                      onPressed: () => onDelete(e),
                      iconData: Icons.delete_outline,
                      iconColor: const Color(0xFFDC2626),
                      size: 30,
                      rightPadding: 0,
                      backgroundColor: Colors.transparent,
                      borderColor: Colors.transparent,
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ─── Status chip ──────────────────────────────────────────────────────────────

class _ExpenseStatusChip extends StatelessWidget {
  final SalesmanExpenseStatus status;
  const _ExpenseStatusChip({required this.status});

  static ({Color bg, Color fg, String label}) _style(SalesmanExpenseStatus s) {
    return switch (s) {
      SalesmanExpenseStatus.pending => (
        bg: const Color(0xFFFEF3C7),
        fg: const Color(0xFF92400E),
        label: 'PENDING',
      ),
      SalesmanExpenseStatus.approved => (
        bg: const Color(0xFFD1FAE5),
        fg: const Color(0xFF065F46),
        label: 'APPROVED',
      ),
      SalesmanExpenseStatus.rejected => (
        bg: const Color(0xFFFEE2E2),
        fg: const Color(0xFF991B1B),
        label: 'REJECTED',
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
      child: Text(s.label, style: AppTypography.c2Bold.copyWith(color: s.fg)),
    );
  }
}
