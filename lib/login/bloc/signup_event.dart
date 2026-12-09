import 'package:bloc_imp/login/model/signup_request_model.dart';
import 'package:equatable/equatable.dart';

abstract class SignupEvent extends Equatable {

}
class SignupReqEvent extends SignupEvent {
  final SignupRequestModel? signupRequest;
  SignupReqEvent({this.signupRequest});

  @override
  // TODO: implement props
  List<Object?> get props => [signupRequest];
}