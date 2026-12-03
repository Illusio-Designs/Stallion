import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/models/salesman_checkins.dart';
import '../../data/repo/party_repo.dart';
import '../../data/repo/salesman_checkin_repo.dart';
import 'checkin_state.dart';

class CheckinNotifier extends StateNotifier<CheckinState> {
  final SalesmanCheckinRepo salesmanCheckinRepo;
  final PartyRepo partyRepo;

  CheckinNotifier({required this.salesmanCheckinRepo, required this.partyRepo})
    : super(const CheckinState());

  Future<void> loadParties(String salesmanId) async {
    final parties = await partyRepo.getSalesmanParties(salesmanId);
    state = state.copyWith(
      parties: parties,
    );
  }

  Future<void> loadCheckins(String salesmanId) async {
    if (salesmanId.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        checkins: const [],
        errorMessage: 'Salesman profile not found',
      );
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: '');
    final checkins = await salesmanCheckinRepo.getCheckins(salesmanId);
    state = state.copyWith(
      checkins: checkins,
      isLoading: false,
      errorMessage: salesmanCheckinRepo.errorMessage,
    );
  }

  Future<bool> createCheckin(SalesmanCheckInModel checkin) async {
    state = state.copyWith(errorMessage: '');
    final result = await salesmanCheckinRepo.createCheckin(checkin);
    if (result != null) {
      final checkins = await salesmanCheckinRepo.reloadAfterMutation();
      state = state.copyWith(checkins: checkins);
      return true;
    } else {
      state = state.copyWith(errorMessage: salesmanCheckinRepo.errorMessage);
      return false;
    }
  }

  Future<bool> updateCheckin(SalesmanCheckInModel checkin) async {
    state = state.copyWith(errorMessage: '');
    final result = await salesmanCheckinRepo.updateCheckin(checkin);
    if (result != null) {
      final checkins = await salesmanCheckinRepo.reloadAfterMutation();
      state = state.copyWith(checkins: checkins);
      return true;
    } else {
      state = state.copyWith(errorMessage: salesmanCheckinRepo.errorMessage);
      return false;
    }
  }

  Future<bool> deleteCheckin(String checkinId) async {
    state = state.copyWith(errorMessage: '');
    final result = await salesmanCheckinRepo.deleteCheckin(checkinId);
    if (result) {
      final checkins = await salesmanCheckinRepo.reloadAfterMutation();
      state = state.copyWith(checkins: checkins);
      return true;
    } else {
      state = state.copyWith(errorMessage: salesmanCheckinRepo.errorMessage);
      return false;
    }
  }
}
