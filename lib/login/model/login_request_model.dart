class LoginRequest {
  String? email;
  String? password;
  bool? rememberMe;

  LoginRequest({this.email, this.password, this.rememberMe});

  LoginRequest.fromJson(Map<String, dynamic> json) {
    email = json['email'];
    password = json['password'];
    rememberMe = json['rememberMe'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['email'] = this.email;
    data['password'] = this.password;
    data['rememberMe'] = this.rememberMe;
    return data;
  }
}
