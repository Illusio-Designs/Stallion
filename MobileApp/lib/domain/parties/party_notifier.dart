import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/models/party_model.dart';
import '../../data/repo/party_repo.dart';
import 'party_state.dart';

class PartyNotifier extends StateNotifier<PartyState> {
  final PartyRepo partyRepo;

  PartyNotifier({required this.partyRepo}) : super(const PartyState());

  Future<void> loadParties() async {
    final parties = await partyRepo.getMyParties();
    state = state.copyWith(
      parties: parties,
      errorMessage: partyRepo.errorMessage,
    );
  }

  Future<bool> deleteParty(String partyId) async {
    final success = await partyRepo.deleteParty(partyId);
    if (success) {
      loadParties();
      return true;
    } else {
      state = state.copyWith(errorMessage: partyRepo.errorMessage);
    }
    return false;
  }

  Future<bool> createParty(PartyModel party) async {
    final success = await partyRepo.createParty(party);
    if (success) {
      await loadParties();
      return true;
    } else {
      state = state.copyWith(errorMessage: partyRepo.errorMessage);
      return false;
    }
  }

  Future<bool> updateParty(PartyModel party) async {
    final success = await partyRepo.updateParty(party);
    if (success) {
      await loadParties();
      return true;
    } else {
      state = state.copyWith(errorMessage: partyRepo.errorMessage);
      return false;
    }
  }

  /// On-site capture ("I'm at shop"): sets the party's TRUSTED verified
  /// location so the 250m visit geofence can enforce.
  Future<bool> verifyPartyLocation({
    required String partyId,
    required double latitude,
    required double longitude,
    double? accuracy,
  }) async {
    final success = await partyRepo.verifyPartyLocation(
      partyId: partyId,
      latitude: latitude,
      longitude: longitude,
      accuracy: accuracy,
    );
    if (success) {
      await loadParties();
      return true;
    }
    state = state.copyWith(errorMessage: partyRepo.errorMessage);
    return false;
  }
}
