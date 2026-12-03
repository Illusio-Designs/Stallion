import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../constants/user_roles.dart';
import '../../../domain/user/user_provider.dart';
import '../../checkins/checkin_list_screen.dart';
import '../../orders/orders_dashboard.dart';

/// Fourth bottom-nav tab: Visit for salesmen, Orders for distributors.
class RoleFourthTabView extends ConsumerWidget {
  const RoleFourthTabView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userProvider).role;

    if (role == UserRoles.salesman) {
      return const CheckinListScreen(embedded: true);
    }
    if (role == UserRoles.distributor) {
      return const OrdersDashboard(embedded: true);
    }

    return const SizedBox.shrink();
  }
}
