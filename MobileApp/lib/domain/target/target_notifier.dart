import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/models/salesman_target.dart';
import '../../data/repo/salesman_targets_repo.dart';
import 'target_state.dart';

class TargetNotifier extends StateNotifier<TargetState> {
  final SalesmanTargetsRepo salesmanTargetsRepo;

  String? _salesmanId;

  TargetNotifier({required this.salesmanTargetsRepo})
    : super(const TargetState());

  Future<void> loadTargets(String salesmanId) async {
    _salesmanId = salesmanId;
    state = state.copyWith(errorMessage: '');
    final targets = await salesmanTargetsRepo.getTargetsBySalesmanId(
      salesmanId,
    );
    state = state.copyWith(
      targets: targets,
      errorMessage: salesmanTargetsRepo.errorMessage,
    );
  }

  Future<void> _reloadTargets() async {
    if (_salesmanId != null && _salesmanId!.isNotEmpty) {
      await loadTargets(_salesmanId!);
    }
  }

  Future<bool> createTarget(SalesmanTargetModel target) async {
    state = state.copyWith(errorMessage: '');
    final result = await salesmanTargetsRepo.createTarget(target: target);
    if (result != null) {
      await _reloadTargets();
      return true;
    } else {
      state = state.copyWith(errorMessage: salesmanTargetsRepo.errorMessage);
      return false;
    }
  }

  Future<bool> updateTarget(SalesmanTargetModel target) async {
    state = state.copyWith(errorMessage: '');
    final result = await salesmanTargetsRepo.updateTarget(target: target);
    if (result != null) {
      await _reloadTargets();
      return true;
    } else {
      state = state.copyWith(errorMessage: salesmanTargetsRepo.errorMessage);
      return false;
    }
  }

  Future<bool> deleteTarget(String targetId) async {
    state = state.copyWith(errorMessage: '');
    final result = await salesmanTargetsRepo.deleteTarget(targetId: targetId);
    if (result) {
      await _reloadTargets();
      return true;
    } else {
      state = state.copyWith(errorMessage: salesmanTargetsRepo.errorMessage);
      return false;
    }
  }
}
