import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/repo/salesman_targets_repo.dart';
import '../../utils/get_it_instance.dart';
import 'target_notifier.dart';
import 'target_state.dart';

final targetProvider = StateNotifierProvider<TargetNotifier, TargetState>((
  ref,
) {
  final salesmanTargetsRepo = getIt.get<SalesmanTargetsRepo>();
  return TargetNotifier(salesmanTargetsRepo: salesmanTargetsRepo);
});
