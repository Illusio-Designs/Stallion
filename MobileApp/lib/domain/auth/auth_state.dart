import 'package:equatable/equatable.dart';

import '../../constants/user_roles.dart';

class AuthState extends Equatable {
  final String? accessToken;
  final String? errorMessage;
  final String? phoneNumber;
  final String? otpReqId;
  final UserRoles? role;

  const AuthState({
    this.accessToken,
    this.errorMessage,
    this.phoneNumber,
    this.otpReqId,
    this.role,
  });

  AuthState copyWith({
    String? accessToken,
    String? errorMessage,
    String? phoneNumber,
    String? otpReqId,
    UserRoles? role,
    bool clearPhoneNumber = false,
    bool clearOtpReqId = false,
  }) {
    return AuthState(
      accessToken: accessToken ?? this.accessToken,
      errorMessage: errorMessage ?? this.errorMessage,
      phoneNumber: clearPhoneNumber ? null : (phoneNumber ?? this.phoneNumber),
      otpReqId: clearOtpReqId ? null : (otpReqId ?? this.otpReqId),
      role: role ?? this.role,
    );
  }

  @override
  List<Object?> get props => [accessToken, errorMessage, phoneNumber, otpReqId, role];
}
