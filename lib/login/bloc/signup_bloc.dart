import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/api_state.dart';
import '../model/login_response_model.dart';
import '../repo/signup_repo.dart';
import 'signup_event.dart';
import 'signup_state.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState> {
  SignupBloc() : super(const ApiState()) {
    on<SignupReqEvent>((event, emit) async {
      if (event.signupRequest == null) return;
      emit(state.copyWith(status: ApiStatus.loading, message: "Signing up..."));
      try {
        LoginResponse response = await SignupRepo().signup(
          event.signupRequest!,
        );
        emit(state.copyWith(status: ApiStatus.success, data: response));
      } catch (e) {
        emit(state.copyWith(status: ApiStatus.failure, message: e.toString()));
      }
    });
  }
}
