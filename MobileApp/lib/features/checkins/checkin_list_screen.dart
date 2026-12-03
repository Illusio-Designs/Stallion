import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../domain/checkins/checkin_provider.dart';
import '../../domain/parties/party_provider.dart';
import '../../domain/user/user_provider.dart';
import '../../routes/router_helper.dart';
import '../../routes/routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../../utils/extension/list_utility.dart';
import '../../utils/responsive.dart';
import '../../widgets/appbars/common_app_bar.dart';
import 'widgets/checkin_card.dart';

class CheckinListScreen extends ConsumerStatefulWidget {
  final bool embedded;

  const CheckinListScreen({super.key, this.embedded = false});

  @override
  ConsumerState<CheckinListScreen> createState() => _CheckinListScreenState();
}

class _CheckinListScreenState extends ConsumerState<CheckinListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final salesmanId = ref.read(userProvider).salesman?.salesmanId ?? '';
      ref.read(checkinProvider.notifier).loadCheckins(salesmanId);
      if (salesmanId.isNotEmpty) {
        ref.read(checkinProvider.notifier).loadParties(salesmanId);
      }
    });
  }

  void _openAddCheckin() {
    RouterHelper.push(context, AppRoutes.checkinAdd.name);
  }

  Widget _buildBody() {
    final state = ref.watch(checkinProvider);
    final parties = ref.watch(partyProvider).parties;

    return ResponsiveContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              'Visit Report',
              style: AppTypography.h5Bold.copyWith(color: AppColors.text),
            ),
          ),
          Expanded(
            child: state.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.text),
                  )
                : state.errorMessage.isNotEmpty && state.checkins.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        state.errorMessage,
                        textAlign: TextAlign.center,
                        style: AppTypography.b5Regular.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  )
                : state.checkins.isEmpty
                ? Center(
                    child: Text(
                      'No visit reports yet.',
                      style: AppTypography.b5Regular.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemBuilder: (context, index) => CheckinCard(
                      checkin: state.checkins[index],
                      party: parties.firstWhereOrNull(
                        (p) => p.partyId == state.checkins[index].partyId,
                      ),
                    ),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemCount: state.checkins.length,
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return Stack(
        children: [
          _buildBody(),
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              onPressed: _openAddCheckin,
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
        onPressed: _openAddCheckin,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.textOnPrimary),
      ),
      body: _buildBody(),
    );
  }
}
