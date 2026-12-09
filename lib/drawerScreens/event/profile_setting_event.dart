import 'dart:io';

import 'package:equatable/equatable.dart';

import '../model/setting_request_model.dart';

abstract class ProfileSettingEvent extends Equatable {
  const ProfileSettingEvent();

  @override
  List<Object?> get props => [];
}

class UpdateProfileSettingEvent extends ProfileSettingEvent {
  final SettingRequestModel request;

  const UpdateProfileSettingEvent({required this.request});

  @override
  List<Object?> get props => [request];
}

class UploadProfileImageEvent extends ProfileSettingEvent {
  final String userId;
  final File imageFile;

  const UploadProfileImageEvent({
    required this.userId,
    required this.imageFile,
  });

  @override
  List<Object?> get props => [userId, imageFile];
}
