import 'package:equatable/equatable.dart';

import '../../constants/user_roles.dart';
import '../../data/models/distributor_model.dart';
import '../../data/models/event_model.dart';
import '../../data/models/party_model.dart';
import '../../data/models/salesman_expense.dart';
import '../../data/models/salesman_model.dart';
import '../../data/models/user_model.dart';

class UserState extends Equatable {
  final UserModel? currentUser;
  final UserRoles? role;
  final bool isLoading;
  final String? errorMessage;
  final PartyModel? party;
  final SalesmanModel? salesman;
  final DistributorModel? distributor;
  final List<PartyModel> parties;
  final List<EventModel> events;
  final List<SalesmanExpenseModel> salesmanExpenses;

  const UserState({
    this.currentUser,
    this.role,
    this.isLoading = false,
    this.errorMessage,
    this.party,
    this.salesman,
    this.distributor,
    this.parties = const [],
    this.events = const [],
    this.salesmanExpenses = const [],
  });

  UserState copyWith({
    UserModel? currentUser,
    UserRoles? role,
    PartyModel? party,
    SalesmanModel? salesman,
    DistributorModel? distributor,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool clearUser = false,
    bool clearRole = false,
    List<PartyModel>? parties,
    List<EventModel>? events,
    List<SalesmanExpenseModel>? salesmanExpenses,
  }) {
    return UserState(
      currentUser: clearUser ? null : (currentUser ?? this.currentUser),
      role: clearRole ? null : (role ?? this.role),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      party: party ?? this.party,
      salesman: salesman ?? this.salesman,
      distributor: distributor ?? this.distributor,
      parties: parties ?? this.parties,
      events: events ?? this.events,
      salesmanExpenses: salesmanExpenses ?? this.salesmanExpenses,
    );
  }

  @override
  List<Object?> get props => [
    currentUser,
    role,
    isLoading,
    errorMessage,
    party,
    salesman,
    distributor,
    parties,
    events,
  ];
}
