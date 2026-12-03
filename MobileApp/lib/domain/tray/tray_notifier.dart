import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/repo/tray_repo.dart';
import 'tray_state.dart';

class TrayNotifier extends StateNotifier<TrayState> {
  final TrayRepo trayRepo;

  TrayNotifier({required this.trayRepo}) : super(const TrayState());

  Future<void> loadTrayProducts(String trayId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final products = await trayRepo.getTrayProducts(trayId);
    state = state.copyWith(
      trayProducts: products,
      selectedTrayId: trayId,
      errorMessage: trayRepo.errorMessage.isNotEmpty ? trayRepo.errorMessage : null,
      isLoading: false,
    );
  }
}
