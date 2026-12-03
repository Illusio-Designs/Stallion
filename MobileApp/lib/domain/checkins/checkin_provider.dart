import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/repo/party_repo.dart';
import '../../data/repo/salesman_checkin_repo.dart';
import '../../utils/get_it_instance.dart';
import 'checkin_notifier.dart';
import 'checkin_state.dart';

final checkinProvider = StateNotifierProvider<CheckinNotifier, CheckinState>((
  ref,
) {
  final salesmanCheckinRepo = getIt.get<SalesmanCheckinRepo>();
  final partyRepo = getIt.get<PartyRepo>();
  return CheckinNotifier(
    salesmanCheckinRepo: salesmanCheckinRepo,
    partyRepo: partyRepo,
  );
});
