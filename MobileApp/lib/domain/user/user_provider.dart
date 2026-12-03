import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/repo/distributor_repo.dart';
import '../../data/repo/event_repo.dart';
import '../../data/repo/party_repo.dart';
import '../../data/repo/salesman_repo.dart';
import '../../data/repo/user_repo.dart';
import '../../utils/get_it_instance.dart';
import 'user_notifier.dart';
import 'user_state.dart';

final userProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  final userRepo = getIt.get<UserRepo>();
  final partyRepo = getIt.get<PartyRepo>();
  final salesmanRepo = getIt.get<SalesmanRepo>();
  final distributorRepo = getIt.get<DistributorRepo>();
  final eventRepo = getIt.get<EventRepo>();
  return UserNotifier(
    userRepo: userRepo,
    partyRepo: partyRepo,
    salesmanRepo: salesmanRepo,
    distributorRepo: distributorRepo,
    eventRepo: eventRepo,
  );
});
