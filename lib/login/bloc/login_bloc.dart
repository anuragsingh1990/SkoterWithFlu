import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/api_state.dart';
import '../model/login_response_model.dart';
import '../repo/login_repo.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(const ApiState()) {
    on<LoginReqEvent>((event, emit) async {
      emit(state.copyWith(status: ApiStatus.loading, message: "Loading"));
      try {
        LoginResponse loginResponse = await LoginRepo().login(
          event.loginRequest!.email!,
          event.loginRequest!.password!,
          event.loginRequest!.rememberMe!,
        );
        emit(state.copyWith(status: ApiStatus.success, data: loginResponse));
      } catch (e) {
        emit(state.copyWith(status: ApiStatus.failure, message: e.toString()));
      }
    });
  }
}
