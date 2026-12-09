import 'package:bloc_imp/login/model/login_request_model.dart';
import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {}

class LoginReqEvent extends LoginEvent {
  final LoginRequest? loginRequest;

  LoginReqEvent({this.loginRequest});

  @override
  List<Object?> get props => [loginRequest];
}
