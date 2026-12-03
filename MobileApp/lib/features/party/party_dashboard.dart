import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/models/party_model.dart';
import '../../domain/parties/party_provider.dart';
import '../../routes/router_helper.dart';
import '../../routes/routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../../utils/logger.dart';
import '../../utils/responsive.dart';
import '../../widgets/app_card.dart';
import '../../widgets/appbars/common_app_bar.dart';
import '../../widgets/buttons/circle_icon_button.dart';
import '../../widgets/dialogs/confirmation_dialog.dart';
import '../../widgets/scrollable_data_table_host.dart';
import '../../widgets/snackbar/custom_snackbar.dart';
import '../../widgets/stat_card.dart';
import '../home/widgets/dashboard_kpi_grid.dart';

// ─── Filter tab ──────────────────────────────────────────────────────────────

enum _PartyFilter { all, active, inactive }

// ─── Screen ──────────────────────────────────────────────────────────────────

class PartyDashboard extends ConsumerStatefulWidget {
  const PartyDashboard({super.key});

  @override
  ConsumerState<PartyDashboard> createState() => _PartyDashboardState();
}

class _PartyDashboardState extends ConsumerState<PartyDashboard> {
  _PartyFilter _filter = _PartyFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(partyProvider.notifier).loadParties();
    });
  }

  @override
  Widget build(BuildContext context) {
    final parties = ref.watch(partyProvider).parties;
    logger.d('parties: ${parties.length}');
    final active = parties.where((p) => p.isActive).toList();
    final inactive = parties.where((p) => !p.isActive).toList();

    final filtered = switch (_filter) {
      _PartyFilter.all => parties,
      _PartyFilter.active => active,
      _PartyFilter.inactive => inactive,
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar.getAppBar(context),
      floatingActionButton: FloatingActionButton(
        onPressed: () => RouterHelper.push(
          context,
          AppRoutes.addEditParty.name,
          extra: null,
        ),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.textOnPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        child: ResponsiveContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Stat cards ──────────────────────────────────────────────────
              DashboardKpiGrid(
                children: [
                  StatCard(title: 'Total Parties', value: '${parties.length}'),
                  StatCard(
                    title: 'Active Parties',
                    value: '${active.length}',
                    accent: const Color(0xFF059669),
                  ),
                  StatCard(
                    title: 'Inactive Parties',
                    value: '${inactive.length}',
                    accent: const Color(0xFFDC2626),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ── Filter tabs ─────────────────────────────────────────────────
              Container(
                decoration: AppCardDecoration.decoration(),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        active: _filter == _PartyFilter.all,
                        onTap: () => setState(() => _filter = _PartyFilter.all),
                      ),
                      const SizedBox(width: 6),
                      _FilterChip(
                        label: 'Active',
                        active: _filter == _PartyFilter.active,
                        onTap: () =>
                            setState(() => _filter = _PartyFilter.active),
                      ),
                      const SizedBox(width: 6),
                      _FilterChip(
                        label: 'Inactive',
                        active: _filter == _PartyFilter.inactive,
                        onTap: () =>
                            setState(() => _filter = _PartyFilter.inactive),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ── Table section ───────────────────────────────────────────────
              _PartyTableSection(parties: filtered, isLoading: false),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Filter chip ─────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppTypography.c1Medium.copyWith(
            color: active ? AppColors.textOnPrimary : AppColors.grey600,
          ),
        ),
      ),
    );
  }
}

// ─── Table section ────────────────────────────────────────────────────────────

class _PartyTableSection extends ConsumerWidget {
  final List<PartyModel> parties;
  final bool isLoading;

  const _PartyTableSection({required this.parties, required this.isLoading});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: AppCardDecoration.decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Party',
            style: AppTypography.b4Bold.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 10),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (parties.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.people_outline,
                      size: 48,
                      color: AppColors.grey300,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No parties found.',
                      style: AppTypography.b5Regular.copyWith(
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            _PartyTable(parties: parties),
        ],
      ),
    );
  }
}

// ─── Table ────────────────────────────────────────────────────────────────────

class _PartyTable extends ConsumerWidget {
  final List<PartyModel> parties;
  const _PartyTable({required this.parties});

  static const double _headingH = 38;
  static const double _rowH = 48;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tableHeight = _headingH + parties.length * _rowH + 2;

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
          DataColumn2(label: Text('PARTY NAME'), size: ColumnSize.L),
          DataColumn2(label: Text('TRADE NAME'), size: ColumnSize.M),
          DataColumn2(label: Text('CONTACT PERSON'), size: ColumnSize.M),
          DataColumn2(label: Text('PHONE'), size: ColumnSize.S),
          DataColumn2(label: Text('STATUS'), size: ColumnSize.S),
          DataColumn2(label: Text('ACTION'), fixedWidth: 100),
        ],
        rows: List.generate(parties.length, (i) {
          final p = parties[i];
          return DataRow(
            cells: [
              DataCell(Text('${i + 1}')),
              DataCell(
                Text(p.partyName, overflow: TextOverflow.ellipsis, maxLines: 1),
              ),
              DataCell(
                Text(
                  p.tradeName ?? '-',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              DataCell(
                Text(
                  p.contactPerson ?? '-',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              DataCell(Text(p.phone ?? '-')),
              const DataCell(_ActiveBadge(isActive: true)),
              DataCell(
                Row(
                  children: [
                    CircularIconButton(
                      iconData: Icons.edit_outlined,
                      onPressed: () => RouterHelper.push(
                        context,
                        AppRoutes.addEditParty.name,
                        extra: p,
                      ),
                      backgroundColor: Colors.transparent,
                      borderColor: Colors.transparent,
                      iconColor: AppColors.primary,
                      size: 30,
                      rightPadding: 0,
                    ),
                    CircularIconButton(
                      iconData: Icons.delete_outline,
                      onPressed: () {
                        ConfirmationDialog.show(
                          context: context,
                          message:
                              'Are you sure you want to delete this party?',
                          primaryButtonText: 'Delete',
                          onPrimaryButtonPressed: () async {
                            final success = await ref
                                .read(partyProvider.notifier)
                                .deleteParty(p.partyId);
                            if (success) {
                              CustomSnackBar.showSnack(
                                snackBarType: SnackBarType.success,
                                message: 'Party deleted successfully',
                              );
                            } else {
                              CustomSnackBar.showSnack(
                                snackBarType: SnackBarType.error,
                                message: 'Failed to delete party',
                              );
                            }
                            if (context.mounted) {
                              RouterHelper.pop<void>(context);
                            }
                          },
                          secondaryButtonText: 'Cancel',
                          onSecondaryButtonPressed: () {
                            RouterHelper.pop<void>(context);
                          },
                        );
                      },
                      backgroundColor: Colors.transparent,
                      borderColor: Colors.transparent,
                      iconColor: const Color(0xFFDC2626),
                      size: 30,
                      rightPadding: 0,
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

// ─── Active badge ─────────────────────────────────────────────────────────────

class _ActiveBadge extends StatelessWidget {
  final bool isActive;
  const _ActiveBadge({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'ACTIVE' : 'INACTIVE',
        style: AppTypography.c2Bold.copyWith(
          color: isActive ? const Color(0xFF065F46) : const Color(0xFF991B1B),
        ),
      ),
    );
  }
}
