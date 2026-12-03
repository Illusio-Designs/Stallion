import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/repo/auth_repo.dart';
import '../../utils/get_it_instance.dart';
import '../services/shared_pref_service.dart';
import 'auth_notifier.dart';
import 'auth_state.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepo = getIt.get<AuthRepo>();
  final sharedPrefService = getIt.get<SharedPrefService>();
  return AuthNotifier(authRepo: authRepo, sharedPrefService: sharedPrefService);
});
