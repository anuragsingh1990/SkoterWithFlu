import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:realm/realm.dart';

import '../../network/api_constants.dart';
import '../../database/realm_models.dart';

class DashboardRepository {
  // 1. FCM Token Registration
  Future<void> registerFcmToken(
    String baseUrl,
    Map<String, String> headers,
  ) async {
    try {
      const token = "mock_device_push_token_here";
      final response = await http.post(
        Uri.parse('$baseUrl${ApiConstants.pushToken}'),
        headers: headers,
        body: jsonEncode({"token": token}),
      );
      debugPrint("API 1 [FCM Token]: Status ${response.statusCode}");
    } catch (e) {
      debugPrint("API 1 [FCM Token] error: $e");
    }
  }

  // 2. Global Notification Unread Count
  Future<int> fetchGlobalNotificationCount(
    String baseUrl,
    Map<String, String> headers,
    double lat,
    double lng,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${ApiConstants.unreadNotificationCount(lat, lng)}'),
        headers: headers,
      );
      debugPrint("API 2 [Unread Count]: Status ${response.statusCode}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data']?['unreadCount'] ?? 0;
      }
    } catch (e) {
      debugPrint("API 2 [Unread Count] error: $e");
    }
    return 0;
  }

  // 3. Active Premium Membership
  Future<bool> fetchActivePremiumMembership(
    String membershipBaseUrl,
    Map<String, String> headers,
    String userId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$membershipBaseUrl${ApiConstants.activePremiumMembership(userId)}',
        ),
        headers: headers,
      );
      debugPrint("API 3 [Premium Membership]: Status ${response.statusCode}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data']?['isActiveMember'] ?? false;
      }
    } catch (e) {
      debugPrint("API 3 [Premium Membership] error: $e");
    }
    return false;
  }

  // 4. User Dashboard (Feeds & Stats)
  Future<void> fetchUserDashboardWorkouts(
    String baseUrl,
    Map<String, String> headers,
    String userId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${ApiConstants.userWorkouts(userId)}'),
        headers: headers,
      );
      debugPrint("API 4 [User Workouts]: Status ${response.statusCode}");
    } catch (e) {
      debugPrint("API 4 [User Workouts] error: $e");
    }
  }

  // 5. Club Events
  Future<void> fetchClubEvents(
    String baseUrl,
    Map<String, String> headers,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${ApiConstants.clubEvents}'),
        headers: headers,
      );
      debugPrint("API 5 [Club Events]: Status ${response.statusCode}");
    } catch (e) {
      debugPrint("API 5 [Club Events] error: $e");
    }
  }

  // 6. Friends List
  Future<int> fetchFriendsList(
    String baseUrl,
    Map<String, String> headers,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${ApiConstants.friends}'),
        headers: headers,
      );
      debugPrint("API 6 [Friends List]: Status ${response.statusCode}");
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.length;
      }
    } catch (e) {
      debugPrint("API 6 [Friends List] error: $e");
    }
    return 0;
  }

  // 7. Friend Requests
  Future<int> fetchFriendRequests(
    String baseUrl,
    Map<String, String> headers,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${ApiConstants.friendRequests}'),
        headers: headers,
      );
      debugPrint("API 7 [Friend Requests]: Status ${response.statusCode}");
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final incoming = data
            .where((req) => req['isIncoming'] == true)
            .toList();
        return incoming.length;
      }
    } catch (e) {
      debugPrint("API 7 [Friend Requests] error: $e");
    }
    return 0;
  }

  // 8. Snow Conditions
  Future<void> fetchSnowConditions(
    String baseUrl,
    Map<String, String> headers,
    double lat,
    double lng,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${ApiConstants.snowConditions(lat, lng)}'),
        headers: headers,
      );
      debugPrint("API 8 [Snow Conditions]: Status ${response.statusCode}");
    } catch (e) {
      debugPrint("API 8 [Snow Conditions] error: $e");
    }
  }

  // 9. Sync System Data with Realm
  Future<bool> performSystemDataSync(Realm realm) async {
    final allClients = realm.all<Client>();
    if (allClients.isEmpty) {
      debugPrint("Realm is empty! Fetching master club list (system-data)...");
      try {
        await Future.delayed(const Duration(seconds: 2)); // Mock API delay
        final mockClubsFromServer = [
          Client(
            1,
            'Oslo Snowmobile Club',
            latitude: 59.9139,
            longitude: 10.7522,
            geofenceData: 'polygons...',
          ),
          Client(
            2,
            'Tromsø Riders',
            latitude: 69.6492,
            longitude: 18.9553,
            geofenceData: 'polygons...',
          ),
        ];
        realm.write(() {
          realm.addAll(mockClubsFromServer);
        });
        debugPrint(
          "Successfully saved ${mockClubsFromServer.length} clubs to Realm for offline geofencing.",
        );
        return true;
      } catch (e) {
        debugPrint("Error syncing clubs: $e");
        return false;
      }
    } else {
      debugPrint(
        "Offline-First: Found ${allClients.length} clubs in Realm. Skipping system-data download.",
      );
      return false;
    }
  }
}
