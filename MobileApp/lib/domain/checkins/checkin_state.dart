import 'package:equatable/equatable.dart';

import '../../data/models/party_model.dart';
import '../../data/models/salesman_checkins.dart';

class CheckinState extends Equatable {
  final List<SalesmanCheckInModel> checkins;
  final List<PartyModel> parties;
  final String errorMessage;
  final bool isLoading;

  const CheckinState({
    this.checkins = const [],
    this.parties = const [],
    this.errorMessage = '',
    this.isLoading = false,
  });

  CheckinState copyWith({
    List<SalesmanCheckInModel>? checkins,
    List<PartyModel>? parties,
    String? errorMessage,
    bool? isLoading,
  }) {
    return CheckinState(
      checkins: checkins ?? this.checkins,
      parties: parties ?? this.parties,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [checkins, parties, errorMessage, isLoading];
}
