class SignupRequestModel {
  final String firstName;
  final String email;
  final String password;
  final String lastName;

  SignupRequestModel({
    required this.firstName,
    required this.email,
    required this.password,
    required this.lastName,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['firstName'] = firstName;
    data['email'] = email;
    data['password'] = password;
    data['lastName'] = lastName;
    return data;
  }
}
