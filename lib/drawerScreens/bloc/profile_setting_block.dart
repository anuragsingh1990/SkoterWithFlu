import 'package:flutter_bloc/flutter_bloc.dart';
import '../../common/api_state.dart';
import '../event/profile_setting_event.dart';
import '../repo/setting_repo.dart';
import '../state/profile_setting_state.dart';

class ProfileSettingBloc
    extends Bloc<ProfileSettingEvent, ProfileSettingState> {
  final SettingRepo _settingRepo = SettingRepo();

  ProfileSettingBloc() : super(const ApiState()) {
    on<UpdateProfileSettingEvent>((event, emit) async {
      emit(
        state.copyWith(
          status: ApiStatus.loading,
          message: "Updating settings...",
        ),
      );
      try {
        final response = await _settingRepo.updateSettings(event.request);
        if (response.success) {
          emit(
            state.copyWith(
              status: ApiStatus.success,
              data: response,
              message: response.message ?? "Settings updated successfully!",
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: ApiStatus.failure,
              message: response.message ?? "Failed to update settings.",
            ),
          );
        }
      } catch (e) {
        emit(
          state.copyWith(
            status: ApiStatus.failure,
            message: e.toString(),
          ),
        );
      }
    });

    on<UploadProfileImageEvent>((event, emit) async {
      emit(
        state.copyWith(
          status: ApiStatus.loading,
          message: "Uploading profile image...",
        ),
      );
      try {
        final response = await _settingRepo.uploadProfileImageAndSyncSettings(
          userId: event.userId,
          imageFile: event.imageFile,
        );
        if (response.success) {
          emit(
            state.copyWith(
              status: ApiStatus.success,
              data: response,
              message: response.message ?? "Profile picture updated successfully!",
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: ApiStatus.failure,
              message: response.message ?? "Failed to upload profile picture.",
            ),
          );
        }
      } catch (e) {
        emit(
          state.copyWith(
            status: ApiStatus.failure,
            message: e.toString(),
          ),
        );
      }
    });
  }
}
