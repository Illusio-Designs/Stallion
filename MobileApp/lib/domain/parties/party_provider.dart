import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/repo/party_repo.dart';
import '../../utils/get_it_instance.dart';
import 'party_notifier.dart';
import 'party_state.dart';

final partyProvider = StateNotifierProvider<PartyNotifier, PartyState>((ref) {
  final partyRepo = getIt.get<PartyRepo>();
  return PartyNotifier(partyRepo: partyRepo);
});
