import '../../network/api_response.dart';

/// Typedef linking generic ApiResponse wrapper with SettingData payload
typedef SettingResponseModel = ApiResponse<SettingData>;

class SettingData {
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
  final String? createdDate;
  final String? password;
  final bool? isPremiumMember;
  final String? premiumMembershipValidUntil;
  final String? roleName;
  final String? roleId;
  final String? clientName;
  final String? clientId;
  final String? token;
  final String? identityToken;
  final int? gender;
  final int? weight;
  final int? age;
  final bool? isSubscribed;
  final int? emailType;
  final String? userGroupId;
  final String? userResources;
  final List<dynamic>? clientCoordinates;
  final String? clientLogo;
  final String? language;
  final String? license;
  final String? serviceAuthenticationToken;
  final bool? isStakeholderClient;
  final List<String>? favouriteClients;
  final List<PublicUserSetting>? publicUserSettings;

  const SettingData({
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
    this.createdDate,
    this.password,
    this.isPremiumMember,
    this.premiumMembershipValidUntil,
    this.roleName,
    this.roleId,
    this.clientName,
    this.clientId,
    this.token,
    this.identityToken,
    this.gender,
    this.weight,
    this.age,
    this.isSubscribed,
    this.emailType,
    this.userGroupId,
    this.userResources,
    this.clientCoordinates,
    this.clientLogo,
    this.language,
    this.license,
    this.serviceAuthenticationToken,
    this.isStakeholderClient,
    this.favouriteClients,
    this.publicUserSettings,
  });

  /// Get setting value by key name
  String? getSettingValue(String key) {
    if (publicUserSettings == null) return null;
    for (final item in publicUserSettings!) {
      if (item.key?.toLowerCase() == key.toLowerCase()) {
        return item.value;
      }
    }
    return null;
  }

  /// Get profile image path
  String? get profileImage => getSettingValue('Image');

  /// Helper boolean getters
  bool get isScreenAlwaysOn => getSettingValue('ScreenAlwaysOn')?.toLowerCase() == 'true';
  bool get isSyncOnWifi => getSettingValue('SyncOnWifi')?.toLowerCase() == 'true';
  bool get isAutoPauseSpeed => getSettingValue('AutoPauseSpeed')?.toLowerCase() == 'true';
  bool get isEnableSosButton => getSettingValue('EnableSosButton')?.toLowerCase() == 'true';

  factory SettingData.fromJson(Map<String, dynamic> json) {
    return SettingData(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? json['username'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      fullName: json['fullName'] as String?,
      username: json['username'] as String? ?? '',
      phone: json['phone'] as String?,
      cellphone: json['cellphone'] as String?,
      isConfirmed: json['isConfirmed'] as bool? ?? false,
      isDeleted: json['isDeleted'] as bool?,
      createdDate: json['createdDate'] as String?,
      password: json['password'] as String?,
      isPremiumMember: json['isPremiumMember'] as bool?,
      premiumMembershipValidUntil: json['premiumMembershipValidUntil'] as String?,
      roleName: json['roleName'] as String?,
      roleId: json['roleId'] as String?,
      clientName: json['clientName'] as String?,
      clientId: json['clientId'] as String?,
      token: json['token'] as String?,
      identityToken: json['identityToken'] as String?,
      gender: (json['gender'] as num?)?.toInt(),
      weight: (json['weight'] as num?)?.toInt(),
      age: (json['age'] as num?)?.toInt(),
      isSubscribed: json['isSubscribed'] as bool?,
      emailType: (json['emailType'] as num?)?.toInt(),
      userGroupId: json['userGroupId'] as String?,
      userResources: json['userResources'] as String?,
      clientCoordinates: json['clientCoordinates'] as List<dynamic>?,
      clientLogo: json['clientLogo'] as String?,
      language: json['language'] as String?,
      license: json['license'] as String?,
      serviceAuthenticationToken: json['serviceAuthenticationToken'] as String?,
      isStakeholderClient: json['isStakeholderClient'] as bool?,
      favouriteClients: (json['favouriteClients'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      publicUserSettings: (json['publicUserSettings'] as List<dynamic>?)
          ?.map((e) => PublicUserSetting.fromJson(e as Map<String, dynamic>))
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
        'createdDate': createdDate,
        'password': password,
        'isPremiumMember': isPremiumMember,
        'premiumMembershipValidUntil': premiumMembershipValidUntil,
        'roleName': roleName,
        'roleId': roleId,
        'clientName': clientName,
        'clientId': clientId,
        'token': token,
        'identityToken': identityToken,
        'gender': gender,
        'weight': weight,
        'age': age,
        'isSubscribed': isSubscribed,
        'emailType': emailType,
        'userGroupId': userGroupId,
        'userResources': userResources,
        'clientCoordinates': clientCoordinates,
        'clientLogo': clientLogo,
        'language': language,
        'license': license,
        'serviceAuthenticationToken': serviceAuthenticationToken,
        'isStakeholderClient': isStakeholderClient,
        'favouriteClients': favouriteClients,
        'publicUserSettings':
            publicUserSettings?.map((e) => e.toJson()).toList(),
      };
}

class PublicUserSetting {
  final String? key;
  final String? value;

  const PublicUserSetting({this.key, this.value});

  factory PublicUserSetting.fromJson(Map<String, dynamic> json) {
    return PublicUserSetting(
      key: json['key'] as String?,
      value: json['value'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'value': value,
      };
}
