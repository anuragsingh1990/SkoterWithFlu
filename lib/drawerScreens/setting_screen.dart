import 'dart:convert';
import 'dart:io';

import 'package:bloc_imp/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../common/app_header.dart';
import '../common/app_setting_section.dart';
import '../login/model/login_response_model.dart';
import '../network/api_constants.dart';
import '../storage/user_storage.dart';
import 'bloc/profile_setting_block.dart';
import 'event/profile_setting_event.dart';
import 'model/setting_request_model.dart';
import 'state/profile_setting_state.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Column(
          children: [
            AppHeader(
              title: 'Settings',
              showBackButton: true,
              showNotificationIcon: false,
              showFavoriteIcon: false,
              showMoreIcon: false,
              onNotificationTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Notifications tapped')),
                );
              },
              onFavoriteTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Favorite tapped')),
                );
              },
              onMoreTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('More options tapped')),
                );
              },
            ),
            const TabBar(
              labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              unselectedLabelStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.normal,
              ),
              labelColor: Colors.black,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.blue,
              tabs: [
                Tab(text: 'App Setting'),
                Tab(text: 'Profile Setting'),
              ],
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [SizedBox(height: 16), _AppSettingClass()],
                    ),
                  ),
                  SingleChildScrollView(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [SizedBox(height: 16), _ProfileSettingClass()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppSettingClass extends StatefulWidget {
  const _AppSettingClass();

  @override
  State<_AppSettingClass> createState() => _AppSettingClassState();
}

class _AppSettingClassState extends State<_AppSettingClass> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: null,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.blue,
              backgroundColor: Colors.blue,
              side: const BorderSide(color: Colors.blue, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Privacy Policy',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: null,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey,
              backgroundColor: Colors.grey,
              side: const BorderSide(color: Colors.grey, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Clear Cache',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "After clearing cache data will be retrieved again.",
          style: TextStyle(fontSize: 14, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        const Text(
          "App Version: 1.0.0",
          style: TextStyle(
            fontSize: 16,
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ProfileSettingClass extends StatefulWidget {
  const _ProfileSettingClass();

  @override
  State<_ProfileSettingClass> createState() => _ProfileSettingClassState();
}

class _ProfileSettingClassState extends State<_ProfileSettingClass> {
  LoginResponse? _user;
  File? _selectedImageFile;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await UserStorage.instance.getUser();
    if (mounted) {
      setState(() {
        _user = user;
      });
    }
  }

  String? _getSettingValue(String key) {
    if (_user?.publicUserSettings == null) return null;
    for (final s in _user!.publicUserSettings!) {
      if (s.key?.toLowerCase() == key.toLowerCase()) {
        return s.value;
      }
    }
    return null;
  }

  bool _getBoolSetting(String key, {bool defaultValue = false}) {
    final val = _getSettingValue(key);
    if (val == null) return defaultValue;
    return val.toLowerCase() == 'true';
  }

  void _showImagePickerModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: Colors.blue,
                  ),
                  title: const Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.blue,
                  ),
                  title: const Text('Take a Photo'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null && mounted) {
        final imageFile = File(pickedFile.path);
        setState(() {
          _selectedImageFile = imageFile;
        });

        // Trigger profile image multipart upload
        _uploadProfileImage(imageFile);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
      }
    }
  }

  void _uploadProfileImage(File imageFile) {
    if (_user == null || _user!.id.isEmpty) return;

    context.read<ProfileSettingBloc>().add(
      UploadProfileImageEvent(userId: _user!.id, imageFile: imageFile),
    );
  }

  void _showEditNameDialog() {
    if (_user == null) return;

    final firstNameController = TextEditingController(
      text: _user?.firstName ?? '',
    );
    final lastNameController = TextEditingController(
      text: _user?.lastName ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Edit Name'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: firstNameController,
                decoration: const InputDecoration(
                  labelText: 'First Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: lastNameController,
                decoration: const InputDecoration(
                  labelText: 'Last Name',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                final newFirstName = firstNameController.text.trim();
                final newLastName = lastNameController.text.trim();
                Navigator.pop(dialogContext);

                _updateProfileName(newFirstName, newLastName);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showAgeDialog() {
    if (_user == null) return;

    int selectedAge = (_user?.age != null && _user!.age! > 0)
        ? _user!.age!
        : 1953;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Age',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          content: _WheelSelector(
            initialValue: selectedAge,
            minValue: 1920,
            maxValue: 2026,
            onSelectedItemChanged: (val) {
              selectedAge = val;
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('CANCEL', style: TextStyle(color: Colors.blue)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _updateProfileField(age: selectedAge);
              },
              child: const Text('SAVE', style: TextStyle(color: Colors.blue)),
            ),
          ],
        );
      },
    );
  }

  void _showWeightDialog() {
    if (_user == null) return;

    int selectedWeight = (_user?.weight != null && _user!.weight! > 0)
        ? _user!.weight!
        : 72;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Weight',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          content: _WheelSelector(
            initialValue: selectedWeight,
            minValue: 1,
            maxValue: 250,
            onSelectedItemChanged: (val) {
              selectedWeight = val;
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('CANCEL', style: TextStyle(color: Colors.blue)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _updateProfileField(weight: selectedWeight);
              },
              child: const Text('SAVE', style: TextStyle(color: Colors.blue)),
            ),
          ],
        );
      },
    );
  }

  void _showGenderDialog() {
    if (_user == null) return;

    int selectedGender = (_user?.gender != null && _user!.gender! > 0)
        ? _user!.gender!
        : 1; // 1: Male, 2: Female

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Gender',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              contentPadding: const EdgeInsets.only(top: 12, bottom: 8),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () {
                      setDialogState(() {
                        selectedGender = 1;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedGender == 1
                                    ? Colors.blue
                                    : Colors.grey,
                                width: 2,
                              ),
                            ),
                            child: selectedGender == 1
                                ? Center(
                                    child: Container(
                                      width: 10,
                                      height: 10,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 16),
                          const Text('Male', style: TextStyle(fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      setDialogState(() {
                        selectedGender = 2;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedGender == 2
                                    ? Colors.blue
                                    : Colors.grey,
                                width: 2,
                              ),
                            ),
                            child: selectedGender == 2
                                ? Center(
                                    child: Container(
                                      width: 10,
                                      height: 10,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 16),
                          const Text('Female', style: TextStyle(fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'CANCEL',
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    _updateProfileField(gender: selectedGender);
                  },
                  child: const Text(
                    'SAVE',
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _updateProfileName(String newFirstName, String newLastName) {
    if (_user == null) return;

    final Map<String, String> settingMap = {};
    if (_user?.publicUserSettings != null) {
      for (final s in _user!.publicUserSettings!) {
        if (s.key != null && s.key!.isNotEmpty && s.value != null) {
          settingMap[s.key!] = s.value!;
        }
      }
    }

    final List<PublicUserSettingRequest> updatedSettingsList = settingMap
        .entries
        .map((e) => PublicUserSettingRequest(key: e.key, value: e.value))
        .toList();

    final newFullName = '$newFirstName $newLastName'.trim();

    final request = SettingRequestModel(
      age: _user!.age ?? 0,
      email: _user!.email,
      favouriteClients:
          _user!.favouriteClients ??
          [
            "736b7c24-61ee-4330-cad4-08da94b9da53",
            "71fafc7f-dddf-4a58-28e1-08d950d9887d",
            "e6e2839b-013b-4aee-290e-08d950d9887d",
            "a5953e92-ec83-4b11-1b14-08da9d3f5a64",
            "9fd3eb28-03f1-4004-f244-08dab1b55d1e",
          ],
      firstName: newFirstName,
      lastName: newLastName,
      fullName: newFullName.isNotEmpty ? newFullName : _user!.fullName,
      gender: _user!.gender ?? 0,
      id: _user!.id,
      isConfirmed: _user!.isConfirmed,
      isDeleted: _user!.isDeleted ?? false,
      isSubscribed: _user!.isSubscribed ?? false,
      publicUserSettings: updatedSettingsList,
      token: _user!.token,
      userGroupId: _user!.userGroupId ?? "00000000-0000-0000-0000-000000000000",
      username: _user!.username.isNotEmpty ? _user!.username : _user!.email,
      weight: _user!.weight ?? 0,
    );

    context.read<ProfileSettingBloc>().add(
      UpdateProfileSettingEvent(request: request),
    );
  }

  void _updateProfileField({int? age, int? weight, int? gender}) {
    if (_user == null) return;

    final Map<String, String> settingMap = {};
    if (_user?.publicUserSettings != null) {
      for (final s in _user!.publicUserSettings!) {
        if (s.key != null && s.key!.isNotEmpty && s.value != null) {
          settingMap[s.key!] = s.value!;
        }
      }
    }

    final List<PublicUserSettingRequest> updatedSettingsList = settingMap
        .entries
        .map((e) => PublicUserSettingRequest(key: e.key, value: e.value))
        .toList();

    final nameFromFirstLast = '${_user!.firstName} ${_user!.lastName}'.trim();

    final request = SettingRequestModel(
      age: age ?? _user!.age ?? 0,
      email: _user!.email,
      favouriteClients:
          _user!.favouriteClients ??
          [
            "736b7c24-61ee-4330-cad4-08da94b9da53",
            "71fafc7f-dddf-4a58-28e1-08d950d9887d",
            "e6e2839b-013b-4aee-290e-08d950d9887d",
            "a5953e92-ec83-4b11-1b14-08da9d3f5a64",
            "9fd3eb28-03f1-4004-f244-08dab1b55d1e",
          ],
      firstName: _user!.firstName,
      lastName: _user!.lastName,
      fullName: (_user!.fullName != null && _user!.fullName!.isNotEmpty)
          ? _user!.fullName
          : nameFromFirstLast,
      gender: gender ?? _user!.gender ?? 0,
      id: _user!.id,
      isConfirmed: _user!.isConfirmed,
      isDeleted: _user!.isDeleted ?? false,
      isSubscribed: _user!.isSubscribed ?? false,
      publicUserSettings: updatedSettingsList,
      token: _user!.token,
      userGroupId: _user!.userGroupId ?? "00000000-0000-0000-0000-000000000000",
      username: _user!.username.isNotEmpty ? _user!.username : _user!.email,
      weight: weight ?? _user!.weight ?? 0,
    );

    context.read<ProfileSettingBloc>().add(
      UpdateProfileSettingEvent(request: request),
    );
  }

  void _updatePublicSetting(String key, String value) {
    if (_user == null) return;

    final Map<String, String> settingMap = {
      'ScreenAlwaysOn': 'false',
      'ReceiveMarketingMessages': 'true',
      'SyncOnWifi': 'true',
      'Units': 'true',
      'AutoPauseSpeed': 'true',
      'Theme': 'true',
      'BeSecureTime': 'true',
      'EnableSosButton': 'true',
      'Image': '',
      'NumberOfWarnings': 'true',
      'MeasurementUnit': 'true',
      'Language': 'true',
    };

    if (_user?.publicUserSettings != null) {
      for (final s in _user!.publicUserSettings!) {
        if (s.key != null && s.key!.isNotEmpty && s.value != null) {
          settingMap[s.key!] = s.value!;
        }
      }
    }

    settingMap[key] = value;

    final List<PublicUserSettingRequest> updatedSettingsList = settingMap
        .entries
        .map((e) => PublicUserSettingRequest(key: e.key, value: e.value))
        .toList();

    final nameFromFirstLast = '${_user!.firstName} ${_user!.lastName}'.trim();

    final request = SettingRequestModel(
      age: _user!.age ?? 0,
      email: _user!.email,
      favouriteClients:
          _user!.favouriteClients ??
          [
            "736b7c24-61ee-4330-cad4-08da94b9da53",
            "71fafc7f-dddf-4a58-28e1-08d950d9887d",
            "e6e2839b-013b-4aee-290e-08d950d9887d",
            "a5953e92-ec83-4b11-1b14-08da9d3f5a64",
            "9fd3eb28-03f1-4004-f244-08dab1b55d1e",
          ],
      firstName: _user!.firstName,
      lastName: _user!.lastName,
      fullName: (_user!.fullName != null && _user!.fullName!.isNotEmpty)
          ? _user!.fullName
          : nameFromFirstLast,
      gender: _user!.gender ?? 0,
      id: _user!.id,
      isConfirmed: _user!.isConfirmed,
      isDeleted: _user!.isDeleted ?? false,
      isSubscribed: _user!.isSubscribed ?? false,
      publicUserSettings: updatedSettingsList,
      token: _user!.token,
      userGroupId: _user!.userGroupId ?? "00000000-0000-0000-0000-000000000000",
      username: _user!.username.isNotEmpty ? _user!.username : _user!.email,
      weight: _user!.weight ?? 0,
    );

    context.read<ProfileSettingBloc>().add(
      UpdateProfileSettingEvent(request: request),
    );
  }

  ImageProvider _getProfileImageProvider() {
    if (_selectedImageFile != null) {
      return FileImage(_selectedImageFile!);
    }

    // Check user publicUserSettings for 'Image' key
    String? imagePath;
    if (_user?.publicUserSettings != null) {
      for (final setting in _user!.publicUserSettings!) {
        if (setting.key?.toLowerCase() == 'image' &&
            setting.value != null &&
            setting.value!.isNotEmpty) {
          imagePath = setting.value;
          break;
        }
      }
    }

    if (imagePath == null || imagePath.trim().isEmpty) {
      return const AssetImage('assets/images/profile_placeholder.png');
    }

    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return NetworkImage(imagePath);
    }

    if (imagePath.startsWith('/')) {
      return NetworkImage('${ApiConstants.imageBaseUrl}$imagePath');
    }

    if (imagePath.startsWith('assets/')) {
      return AssetImage(imagePath);
    }

    try {
      final bytes = base64Decode(imagePath);
      return MemoryImage(bytes);
    } catch (_) {
      return const AssetImage('assets/images/profile_placeholder.png');
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstName = _user?.firstName.isNotEmpty == true
        ? _user!.firstName
        : 'First Name';
    final lastName = _user?.lastName.isNotEmpty == true
        ? _user!.lastName
        : 'Last Name';

    final ageDisplay = (_user?.age != null && _user!.age! > 0)
        ? "${_user!.age}"
        : "1953";

    final weightDisplay = (_user?.weight != null && _user!.weight! > 0)
        ? "${_user!.weight} Kg"
        : "72 Kg";

    final genderDisplay = _user?.gender == 2 ? "Female" : "Male";

    return BlocConsumer<ProfileSettingBloc, ProfileSettingState>(
      listener: (context, state) {
        if (state.isSuccess) {
          _loadUser(); // Reload user from UserStorage (updated by SettingRepo)
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  state.message ?? 'Settings updated successfully!',
                ),
              ),
            );
        } else if (state.isFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message ?? 'Failed to update settings'),
              ),
            );
        }
      },
      builder: (context, state) {
        final isLoading = state.isLoading;

        return Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile picture section
                AppText.subHeading(
                  "Upload Profile Picture",
                  color: Colors.black,
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: isLoading ? null : _showImagePickerModal,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundImage: _getProfileImageProvider(),
                            ),
                            const SizedBox(width: 16),
                            AppText.label(
                              "Choose Profile Picture",
                              color: Colors.black54,
                            ),
                          ],
                        ),
                        const Icon(Icons.arrow_right, color: Colors.black54),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Divider(height: 1, thickness: 0.8, color: Colors.grey.shade300),
                const SizedBox(height: 8),
                AppText.subHeading(
                  "Set your first name and last name",
                  color: Colors.black,
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: isLoading ? null : _showEditNameDialog,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppText.label(firstName, color: Colors.black87),
                            const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Divider(
                          height: 1,
                          thickness: 0.8,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppText.label(lastName, color: Colors.black87),
                            const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Divider(height: 1, thickness: 0.8, color: Colors.grey.shade300),

                const SizedBox(height: 24),

                // Reusable Additional Data Section Block
                AppSettingSection(
                  title: "ADDITIONAL DATA",
                  children: [
                    AppSettingTile(
                      title: "Age",
                      value: ageDisplay,
                      onTap: isLoading ? () {} : _showAgeDialog,
                    ),
                    AppSettingTile(
                      title: "Weight",
                      value: weightDisplay,
                      onTap: isLoading ? () {} : _showWeightDialog,
                    ),
                    AppSettingTile(
                      title: "Gender",
                      value: genderDisplay,
                      onTap: isLoading ? () {} : _showGenderDialog,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                AppSettingSection(
                  title: "LOGS",
                  children: [
                    AppSettingTile(
                      title: "Screen always on during workout",
                      isSwitch: true,
                      switchValue: _getBoolSetting(
                        'ScreenAlwaysOn',
                        defaultValue: false,
                      ),
                      onSwitchChanged: isLoading
                          ? null
                          : (value) {
                              _updatePublicSetting(
                                'ScreenAlwaysOn',
                                value.toString(),
                              );
                            },
                      onTap: () {},
                    ),
                    AppSettingTile(
                      title: "Auto pause speed",
                      value: "10 km/h",
                      onTap: () {},
                    ),
                    AppSettingTile(
                      title: "Sync on Wi-Fi only",
                      isSwitch: true,
                      switchValue: _getBoolSetting(
                        'SyncOnWifi',
                        defaultValue: true,
                      ),
                      onSwitchChanged: isLoading
                          ? null
                          : (value) {
                              _updatePublicSetting(
                                'SyncOnWifi',
                                value.toString(),
                              );
                            },
                      onTap: () {},
                    ),
                    AppSettingTile(
                      title: "ALARM",
                      isSwitch: true,
                      switchValue: _getBoolSetting(
                        'EnableSosButton',
                        defaultValue: true,
                      ),
                      onSwitchChanged: isLoading
                          ? null
                          : (value) {
                              _updatePublicSetting(
                                'EnableSosButton',
                                value.toString(),
                              );
                            },
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                AppSettingSection(
                  title: "CHANGE PASSWORD",
                  children: [
                    AppSettingTile(title: "Change Password", onTap: () {}),
                  ],
                ),

                const SizedBox(height: 24),
                AppSettingSection(
                  title: "DELETE ACCOUNT",
                  children: [
                    AppSettingTile(
                      title: "Delete Account",
                      titleColor: Colors.red,
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
            if (isLoading)
              Positioned.fill(
                child: Container(
                  color: Colors.black26,
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _WheelSelector extends StatefulWidget {
  final int initialValue;
  final int minValue;
  final int maxValue;
  final ValueChanged<int> onSelectedItemChanged;

  const _WheelSelector({
    required this.initialValue,
    required this.minValue,
    required this.maxValue,
    required this.onSelectedItemChanged,
  });

  @override
  State<_WheelSelector> createState() => _WheelSelectorState();
}

class _WheelSelectorState extends State<_WheelSelector> {
  late int _selectedIndex;
  late FixedExtentScrollController _controller;

  @override
  void initState() {
    super.initState();
    final initialIndex = (widget.initialValue - widget.minValue).clamp(
      0,
      widget.maxValue - widget.minValue,
    );
    _selectedIndex = initialIndex;
    _controller = FixedExtentScrollController(initialItem: initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = widget.maxValue - widget.minValue + 1;

    return SizedBox(
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 45,
            left: 0,
            right: 0,
            child: Divider(
              height: 1,
              thickness: 1,
              color: Colors.grey.shade400,
            ),
          ),
          Positioned(
            bottom: 45,
            left: 0,
            right: 0,
            child: Divider(
              height: 1,
              thickness: 1,
              color: Colors.grey.shade400,
            ),
          ),
          ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: 42,
            perspective: 0.002,
            diameterRatio: 2.0,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (index) {
              setState(() {
                _selectedIndex = index;
              });
              widget.onSelectedItemChanged(widget.minValue + index);
            },
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: itemCount,
              builder: (context, index) {
                final isSelected = index == _selectedIndex;
                final value = widget.minValue + index;
                return Center(
                  child: Text(
                    '$value',
                    style: TextStyle(
                      fontSize: isSelected ? 18 : 15,
                      fontWeight: isSelected
                          ? FontWeight.w500
                          : FontWeight.normal,
                      color: isSelected ? Colors.black87 : Colors.grey.shade400,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
