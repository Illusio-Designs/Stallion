import 'dart:io';

import 'package:dio/dio.dart';

import '../../constants/api_routes.dart';
import '../models/user_model.dart';
import '../models/user_role_response.dart';
import 'api_service.dart';
import 'api_task.dart';

class UserApiService extends ApiService {
  Future<ApiTask<UserModel>> getUser({required String accessToken}) async {
    ApiTask<UserModel> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.userRoute,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = UserModel.fromJson(response.data!);
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<List<UserRoleResponse>>> getRole({
    required String accessToken,
  }) async {
    ApiTask<List<UserRoleResponse>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.roleRoute,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data!
            .map((e) => UserRoleResponse.fromJson(e as Map<String, dynamic>))
            .toList();
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<UserModel>> updateUser({
    required String accessToken,
    required String fullName,
    required String email,
    required String phone,
    String? profileImage,
    required String address,
    String? countryId,
    String? stateId,
    String? cityId,
  }) async {
    ApiTask<UserModel> task = ApiTask.empty();
    try {
      // Omit role_id on self-update (backend returns 403 if it changes).
      // Omit image_url when null/unchanged so we don't clear the profile photo.
      final body = <String, dynamic>{
        'name': fullName,
        'email': email,
        'phone': phone,
        'address': address,
      };
      if (profileImage != null && profileImage.isNotEmpty) {
        body['image_url'] = profileImage;
      }
      if (countryId != null) body['country_id'] = countryId;
      if (stateId != null) body['state_id'] = stateId;
      if (cityId != null) body['city_id'] = cityId;

      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.usersRoute,
        ApiRequestType.put,
        body,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = UserModel.fromJson(response.data!);
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<UserModel>> uploadProfileImage({
    required String accessToken,
    required File imageFile,
  }) async {
    ApiTask<UserModel> task = ApiTask.empty();
    try {
      final formData = FormData.fromMap({
        'profile_image': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
      });

      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.uploadProfileRoute,
        ApiRequestType.post,
        formData,
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      if (response.status == ApiStatus.success) {
        if (response.data != null) {
          task.data = UserModel.fromJson(response.data!);
          task.status = ApiStatus.success;
        } else {
          task.errorMessage = 'No data received';
          task.status = ApiStatus.fail;
        }
      } else {
        task.errorMessage = response.errorMessage;
        task.httpStatusCode = response.httpStatusCode;
        task.status = response.status;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }
}
