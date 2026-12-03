import 'dart:io';

import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/user_api_service.dart';
import '../models/user_model.dart';
import '../models/user_role_response.dart';

class UserRepo {
  final SharedPrefService sharedPrefService;
  final UserApiService userApiService;
  UserRepo({required this.sharedPrefService, required this.userApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  UserModel? _user;
  UserModel? get user => _user;

  List<UserRoleResponse>? _roles;
  List<UserRoleResponse>? get roles => _roles;

  Future<UserModel?> getUser() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await userApiService.getUser(accessToken: accessToken);
    if (response.status == ApiStatus.success && response.data != null) {
      _user = response.data!;
      return _user;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  Future<List<UserRoleResponse>?> getRoles() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await userApiService.getRole(accessToken: accessToken);
    if (response.status == ApiStatus.success && response.data != null) {
      _roles = response.data!;
      return _roles;
    } else {
      _errorMessage = response.errorMessage;
      _roles = null;
      return null;
    }
  }

  Future<bool> updateUser({
    String? fullName,
    String? email,
    String? phone,
    String? profileImage,
    String? address,
    String? countryId,
    String? stateId,
    String? cityId,
  }) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return false;
    }
    final response = await userApiService.updateUser(
      accessToken: accessToken,
      email: email ?? _user?.email ?? '',
      phone: phone ?? _user?.phone ?? '',
      profileImage: profileImage,
      fullName: fullName ?? _user?.fullName ?? '',
      address: address ?? _user?.address ?? '',
      countryId: countryId ?? _user?.countryId,
      stateId: stateId ?? _user?.stateId,
      cityId: cityId ?? _user?.cityId,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _errorMessage = '';
      // Update the user in the list if it exists
      final updatedUser = response.data!;
      _user = updatedUser;
      return true;
    } else {
      _errorMessage = response.errorMessage;
      return false;
    }
  }

  Future<bool> uploadProfileImage({required File imageFile}) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return false;
    }
    final response = await userApiService.uploadProfileImage(
      accessToken: accessToken,
      imageFile: imageFile,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _errorMessage = '';
      // Update the user in the list if it exists
      final updatedUser = response.data!;
      _user = updatedUser;
      return true;
    } else {
      _errorMessage = response.errorMessage;
      return false;
    }
  }
}
