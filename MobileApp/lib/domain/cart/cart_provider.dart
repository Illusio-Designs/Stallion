import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../utils/get_it_instance.dart';
import '../services/shared_pref_service.dart';
import 'cart_notifier.dart';
import 'cart_state.dart';

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  final sharedPrefService = getIt.get<SharedPrefService>();
  return CartNotifier(sharedPrefService: sharedPrefService);
});
