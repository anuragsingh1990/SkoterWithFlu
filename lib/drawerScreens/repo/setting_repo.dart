import 'dart:io';

import '../../login/model/login_response_model.dart';
import '../../network/api_client.dart';
import '../../network/api_constants.dart';
import '../../network/api_response.dart';
import '../../storage/user_storage.dart';
import '../model/setting_request_model.dart';
import '../model/setting_response_model.dart';

class SettingRepo {
  /// Upload profile image file using endpoint: public-app/upload/profile-image/{userId}
  Future<ApiResponse<String>> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    final rawJson = await ApiClient.instance.postMultipart(
      ApiConstants.userProfileImage(userId),
      file: imageFile,
      fileFieldName: 'image',
    );

    return ApiResponse<String>.fromJson(
      rawJson as Map<String, dynamic>,
      (dataJson) => dataJson.toString(),
    );
  }

  /// Uploads profile image file first, then saves the resulting image path
  /// to user settings via public-app/sync/user/settings
  Future<SettingResponseModel> uploadProfileImageAndSyncSettings({
    required String userId,
    required File imageFile,
  }) async {
    // 1. Upload profile image
    final imageResponse = await uploadProfileImage(
      userId: userId,
      imageFile: imageFile,
    );

    if (!imageResponse.success ||
        imageResponse.data == null ||
        imageResponse.data!.isEmpty) {
      throw Exception(
        imageResponse.message ?? 'Failed to upload profile image.',
      );
    }

    final String imageResponseUri = imageResponse.data!;

    // 2. Save resulting image URL to user settings
    final currentUser = await UserStorage.instance.getUser();

    final Map<String, String> settingMap = {
      'ScreenAlwaysOn': 'false',
      'ReceiveMarketingMessages': 'true',
      'SyncOnWifi': 'true',
      'Units': 'true',
      'AutoPauseSpeed': 'true',
      'Theme': 'true',
      'BeSecureTime': 'true',
      'EnableSosButton': 'true',
      'Image': imageResponseUri,
      'NumberOfWarnings': 'true',
      'MeasurementUnit': 'true',
      'Language': 'true',
    };

    if (currentUser?.publicUserSettings != null) {
      for (final s in currentUser!.publicUserSettings!) {
        if (s.key != null && s.key!.isNotEmpty && s.value != null) {
          if (s.key!.toLowerCase() != 'image') {
            settingMap[s.key!] = s.value!;
          }
        }
      }
    }

    final List<PublicUserSettingRequest> updatedSettingsList = settingMap
        .entries
        .map((e) => PublicUserSettingRequest(key: e.key, value: e.value))
        .toList();

    final request = SettingRequestModel(
      age: currentUser?.age ?? 0,
      email: currentUser?.email,
      favouriteClients:
          currentUser?.favouriteClients ??
          [
            "736b7c24-61ee-4330-cad4-08da94b9da53",
            "71fafc7f-dddf-4a58-28e1-08d950d9887d",
            "e6e2839b-013b-4aee-290e-08d950d9887d",
            "a5953e92-ec83-4b11-1b14-08da9d3f5a64",
            "9fd3eb28-03f1-4004-f244-08dab1b55d1e",
          ],
      firstName: currentUser?.firstName,
      fullName:
          currentUser?.fullName ??
          '${currentUser?.firstName} ${currentUser?.lastName}'.trim(),
      gender: currentUser?.gender ?? 0,
      id: currentUser?.id ?? userId,
      isConfirmed: currentUser?.isConfirmed ?? false,
      isDeleted: currentUser?.isDeleted ?? false,
      isSubscribed: currentUser?.isSubscribed ?? false,
      lastName: currentUser?.lastName,
      publicUserSettings: updatedSettingsList,
      token: currentUser?.token,
      userGroupId:
          currentUser?.userGroupId ?? "00000000-0000-0000-0000-000000000000",
      username: currentUser?.username.isNotEmpty == true
          ? currentUser!.username
          : (currentUser?.email ?? ''),
      weight: currentUser?.weight ?? 0,
    );

    return await updateSettings(request);
  }

  Future<SettingResponseModel> updateSettings(
    SettingRequestModel request,
  ) async {
    final rawJson = await ApiClient.instance.post(
      ApiConstants.setting,
      body: request.toJson(),
    );

    try {
      final response = SettingResponseModel.fromJson(
        rawJson as Map<String, dynamic>,
        (dataJson) => SettingData.fromJson(dataJson as Map<String, dynamic>),
      );

      // If settings sync returned updated user details, update UserStorage
      if (response.data != null) {
        final settingData = response.data!;
        final currentUser = await UserStorage.instance.getUser();

        final updatedUser = LoginResponse(
          id: settingData.id.isNotEmpty
              ? settingData.id
              : (currentUser?.id ?? ''),
          email: settingData.email.isNotEmpty
              ? settingData.email
              : (currentUser?.email ?? ''),
          firstName: settingData.firstName.isNotEmpty
              ? settingData.firstName
              : (currentUser?.firstName ?? ''),
          lastName: settingData.lastName.isNotEmpty
              ? settingData.lastName
              : (currentUser?.lastName ?? ''),
          fullName: settingData.fullName ?? currentUser?.fullName,
          username: settingData.username.isNotEmpty
              ? settingData.username
              : (currentUser?.username ?? ''),
          phone: settingData.phone ?? currentUser?.phone,
          cellphone: settingData.cellphone ?? currentUser?.cellphone,
          isConfirmed: settingData.isConfirmed,
          isDeleted: settingData.isDeleted ?? currentUser?.isDeleted,
          password: settingData.password ?? currentUser?.password,
          isPremiumMember:
              settingData.isPremiumMember ??
              currentUser?.isPremiumMember ??
              false,
          premiumMembershipValidUntil:
              settingData.premiumMembershipValidUntil ??
              currentUser?.premiumMembershipValidUntil,
          roleName: settingData.roleName ?? currentUser?.roleName,
          clientName: settingData.clientName ?? currentUser?.clientName,
          clientId: settingData.clientId ?? currentUser?.clientId,
          token: settingData.token ?? currentUser?.token,
          userGroupId: settingData.userGroupId ?? currentUser?.userGroupId,
          gender: settingData.gender ?? currentUser?.gender,
          weight: settingData.weight ?? currentUser?.weight,
          age: settingData.age ?? currentUser?.age,
          isSubscribed: settingData.isSubscribed ?? currentUser?.isSubscribed,
          favouriteClients:
              settingData.favouriteClients ?? currentUser?.favouriteClients,
          publicUserSettings:
              settingData.publicUserSettings
                  ?.map((e) => PublicUserSettings(key: e.key, value: e.value))
                  .toList() ??
              currentUser?.publicUserSettings,
        );

        await UserStorage.instance.saveUser(updatedUser);
      }

      return response;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
