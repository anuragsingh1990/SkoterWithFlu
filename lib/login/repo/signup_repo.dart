import '../../network/api_client.dart';
import '../../network/api_constants.dart';
import '../../storage/user_storage.dart';
import '../model/login_response_model.dart';
import '../model/signup_request_model.dart';

class SignupRepo {
  Future<LoginResponse> signup(SignupRequestModel request) async {
    final responseData = await ApiClient.instance.post(
      ApiConstants.signUp,
      body: request.toJson(),
    );

    try {
      final parsedUser = LoginResponse.fromJson(responseData);

      final firstName = parsedUser.firstName.isNotEmpty
          ? parsedUser.firstName
          : request.firstName;
      final lastName = parsedUser.lastName.isNotEmpty
          ? parsedUser.lastName
          : request.lastName;
      final fullName =
          (parsedUser.fullName != null && parsedUser.fullName!.isNotEmpty)
          ? parsedUser.fullName!
          : '$firstName $lastName'.trim();
      final email = parsedUser.email.isNotEmpty
          ? parsedUser.email
          : request.email;

      final user = LoginResponse(
        id: parsedUser.id,
        email: email,
        firstName: firstName,
        lastName: lastName,
        fullName: fullName.isNotEmpty ? fullName : null,
        username: parsedUser.username.isNotEmpty ? parsedUser.username : email,
        phone: parsedUser.phone,
        cellphone: parsedUser.cellphone,
        isConfirmed: parsedUser.isConfirmed,
        isDeleted: parsedUser.isDeleted,
        password: parsedUser.password,
        isPremiumMember: parsedUser.isPremiumMember,
        premiumMembershipValidUntil: parsedUser.premiumMembershipValidUntil,
        roleName: parsedUser.roleName,
        clientName: parsedUser.clientName,
        clientId: parsedUser.clientId,
        token: parsedUser.token,
        userGroupId: parsedUser.userGroupId,
        gender: parsedUser.gender,
        weight: parsedUser.weight,
        age: parsedUser.age,
        isSubscribed: parsedUser.isSubscribed,
        favouriteClients: parsedUser.favouriteClients,
        publicUserSettings: parsedUser.publicUserSettings,
      );

      // Always save user profile to storage so dashboard and app drawer can access it
      await UserStorage.instance.saveUser(user);

      return user;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
