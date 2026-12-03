import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/repo/tray_repo.dart';
import '../../utils/get_it_instance.dart';
import 'tray_notifier.dart';
import 'tray_state.dart';

final trayProvider = StateNotifierProvider<TrayNotifier, TrayState>((ref) {
  final trayRepo = getIt.get<TrayRepo>();
  return TrayNotifier(trayRepo: trayRepo);
});
