class ApiConstants {
  static const String baseUrl = 'http://135.181.65.93:5000/api/';
  static const String imageBaseUrl = 'http://135.181.65.93:5000';

  // Auth & Settings Endpoints
  static const String signIn = 'account/public-app/sign-in';
  static const String signUp = 'account/register-public-user';
  static const String setting = 'public-app/sync/user/settings';
  static String userProfileImage(String userId) =>
      'public-app/upload/profile-image/$userId';

  // Dashboard & Initialization Endpoints
  static const String pushToken = 'public-app/push-token';
  static String unreadNotificationCount(double lat, double lng) =>
      'public-app/notifications/global/unread-count?lat=$lat&lng=$lng';
  static String activePremiumMembership(String userId) =>
      'membership/get-active-premium-membership/$userId';
  static String userWorkouts(String userId) =>
      'public-app/workouts/for-user/$userId';
  static const String clubEvents = 'public-app/sync/events';
  static const String friends = 'friends';
  static const String friendRequests = 'friends/requests';
  static String snowConditions(double lat, double lng) =>
      'snow-conditions?lat=$lat&lng=$lng';
  static const String systemDataSync = 'public-app/sync/system-data';
}
