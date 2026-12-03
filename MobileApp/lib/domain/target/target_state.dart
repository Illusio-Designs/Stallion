import 'package:equatable/equatable.dart';

import '../../data/models/salesman_target.dart';

class TargetState extends Equatable {
  final List<SalesmanTargetModel> targets;
  final String errorMessage;

  const TargetState({this.targets = const [], this.errorMessage = ''});

  TargetState copyWith({
    List<SalesmanTargetModel>? targets,
    String? errorMessage,
  }) {
    return TargetState(
      targets: targets ?? this.targets,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [targets, errorMessage];
}
