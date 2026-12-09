class LoginResponse {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? fullName;
  final String username;
  final String? phone;
  final String? cellphone;
  final bool isConfirmed;
  final bool? isDeleted;
  final String? password;
  final bool isPremiumMember;
  final String? premiumMembershipValidUntil;
  final String? roleName;
  final String? clientName;
  final String? clientId;
  final String? token;
  final String? userGroupId;
  final int? gender;
  final int? weight;
  final int? age;
  final bool? isSubscribed;
  final List<String>? favouriteClients;
  final List<PublicUserSettings>? publicUserSettings;

  const LoginResponse({
    this.id = '',
    this.email = '',
    this.firstName = '',
    this.lastName = '',
    this.fullName,
    this.username = '',
    this.phone,
    this.cellphone,
    this.isConfirmed = false,
    this.isDeleted,
    this.password,
    this.isPremiumMember = false,
    this.premiumMembershipValidUntil,
    this.roleName,
    this.clientName,
    this.clientId,
    this.token,
    this.userGroupId,
    this.gender,
    this.weight,
    this.age,
    this.isSubscribed,
    this.favouriteClients,
    this.publicUserSettings,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json['result'] is Map<String, dynamic>
            ? json['result'] as Map<String, dynamic>
            : json;
    return LoginResponse(
      id: dataMap['id'] as String? ?? '',
      email: dataMap['email'] as String? ?? dataMap['username'] as String? ?? '',
      firstName: dataMap['firstName'] as String? ?? '',
      lastName: dataMap['lastName'] as String? ?? '',
      fullName: dataMap['fullName'] as String?,
      username: dataMap['username'] as String? ?? '',
      phone: dataMap['phone'] as String?,
      cellphone: dataMap['cellphone'] as String?,
      isConfirmed: dataMap['isConfirmed'] as bool? ?? false,
      isDeleted: dataMap['isDeleted'] as bool?,
      password: dataMap['password'] as String?,
      isPremiumMember: dataMap['isPremiumMember'] as bool? ?? false,
      premiumMembershipValidUntil: dataMap['premiumMembershipValidUntil'] as String?,
      roleName: dataMap['roleName'] as String?,
      clientName: dataMap['clientName'] as String?,
      clientId: dataMap['clientId'] as String?,
      token: dataMap['token'] as String?,
      userGroupId: dataMap['userGroupId'] as String?,
      gender: (dataMap['gender'] as num?)?.toInt(),
      weight: (dataMap['weight'] as num?)?.toInt(),
      age: (dataMap['age'] as num?)?.toInt(),
      isSubscribed: dataMap['isSubscribed'] as bool?,
      favouriteClients: (dataMap['favouriteClients'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      publicUserSettings: (dataMap['publicUserSettings'] as List<dynamic>?)
          ?.map((e) => PublicUserSettings.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'firstName': firstName,
    'lastName': lastName,
    'fullName': fullName,
    'username': username,
    'phone': phone,
    'cellphone': cellphone,
    'isConfirmed': isConfirmed,
    'isDeleted': isDeleted,
    'password': password,
    'isPremiumMember': isPremiumMember,
    'premiumMembershipValidUntil': premiumMembershipValidUntil,
    'roleName': roleName,
    'clientName': clientName,
    'clientId': clientId,
    'token': token,
    'userGroupId': userGroupId,
    'gender': gender,
    'weight': weight,
    'age': age,
    'isSubscribed': isSubscribed,
    'favouriteClients': favouriteClients,
    'publicUserSettings':
    publicUserSettings?.map((e) => e.toJson()).toList(),
  };
}

/// Placeholder for `PublicUserSettingsRealm` - replace with your real fields.
class PublicUserSettings {
  final String? key;
  final String? value;

  const PublicUserSettings({this.key, this.value});

  factory PublicUserSettings.fromJson(Map<String, dynamic> json) {
    return PublicUserSettings(
      key: json['key'] as String?,
      value: json['value'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'key': key,
    'value': value,
  };
}