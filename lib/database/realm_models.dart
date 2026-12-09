import 'package:realm/realm.dart';

part 'realm_models.realm.dart';

// Represents the "Client" or "Club" model stored in Realm
@RealmModel()
class _Client {
  @PrimaryKey()
  late int id;

  late String name;
  late String? description;
  late double? latitude;
  late double? longitude;
  late String? geofenceData; // Used for offline map geofencing
}
