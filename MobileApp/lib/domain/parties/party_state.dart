import 'package:equatable/equatable.dart';

import '../../data/models/party_model.dart';

class PartyState extends Equatable {
  final List<PartyModel> parties;
  final String errorMessage;

  const PartyState({this.parties = const [], this.errorMessage = ''});

  PartyState copyWith({List<PartyModel>? parties, String? errorMessage}) {
    return PartyState(
      parties: parties ?? this.parties,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [parties, errorMessage];
}
