import '../../network/api_client.dart';
import '../../network/api_constants.dart';
import '../../storage/user_storage.dart';
import '../model/login_request_model.dart';
import '../model/login_response_model.dart';

class LoginRepo {
  Future<LoginResponse> login(
    String email,
    String password,
    bool rememberMe,
  ) async {
    final body = LoginRequest(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );

    final responseData = await ApiClient.instance.post(
      ApiConstants.signIn,
      body: body.toJson(),
    );

    try {
      final user = LoginResponse.fromJson(responseData);
      await UserStorage.instance.saveUser(user);
      return user;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
