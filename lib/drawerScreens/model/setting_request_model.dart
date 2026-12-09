class SettingRequestModel {
  final int? age;
  final String? email;
  final List<String>? favouriteClients;
  final String? firstName;
  final String? fullName;
  final int? gender;
  final String? id;
  final bool? isConfirmed;
  final bool? isDeleted;
  final bool? isSubscribed;
  final String? lastName;
  final List<PublicUserSettingRequest>? publicUserSettings;
  final String? token;
  final String? userGroupId;
  final String? username;
  final int? weight;

  const SettingRequestModel({
    this.age,
    this.email,
    this.favouriteClients,
    this.firstName,
    this.fullName,
    this.gender,
    this.id,
    this.isConfirmed,
    this.isDeleted,
    this.isSubscribed,
    this.lastName,
    this.publicUserSettings,
    this.token,
    this.userGroupId,
    this.username,
    this.weight,
  });

  factory SettingRequestModel.fromJson(Map<String, dynamic> json) {
    return SettingRequestModel(
      age: (json['age'] as num?)?.toInt(),
      email: json['email'] as String?,
      favouriteClients: (json['favouriteClients'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      firstName: json['firstName'] as String?,
      fullName: json['fullName'] as String?,
      gender: (json['gender'] as num?)?.toInt(),
      id: json['id'] as String?,
      isConfirmed: json['isConfirmed'] as bool?,
      isDeleted: json['isDeleted'] as bool?,
      isSubscribed: json['isSubscribed'] as bool?,
      lastName: json['lastName'] as String?,
      publicUserSettings: (json['publicUserSettings'] as List<dynamic>?)
          ?.map((e) =>
              PublicUserSettingRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
      token: json['token'] as String?,
      userGroupId: json['userGroupId'] as String?,
      username: json['username'] as String?,
      weight: (json['weight'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'age': age,
        'email': email,
        'favouriteClients': favouriteClients,
        'firstName': firstName,
        'fullName': fullName,
        'gender': gender,
        'id': id,
        'isConfirmed': isConfirmed,
        'isDeleted': isDeleted,
        'isSubscribed': isSubscribed,
        'lastName': lastName,
        'publicUserSettings':
            publicUserSettings?.map((e) => e.toJson()).toList(),
        'token': token,
        'userGroupId': userGroupId,
        'username': username,
        'weight': weight,
      };
}

class PublicUserSettingRequest {
  final String? key;
  final String? value;

  const PublicUserSettingRequest({this.key, this.value});

  factory PublicUserSettingRequest.fromJson(Map<String, dynamic> json) {
    return PublicUserSettingRequest(
      key: json['key'] as String?,
      value: json['value'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'value': value,
      };
}
