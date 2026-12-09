import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:realm/realm.dart';

import '../../network/api_constants.dart';
import '../../database/realm_models.dart';
import '../repository/dashboard_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository repository;
  late final Realm _realm;

  DashboardBloc({required this.repository}) : super(const DashboardState()) {
    on<FetchDashboardDataEvent>(_onFetchDashboardData);
    _initRealm();
  }

  void _initRealm() {
    final config = Configuration.local([Client.schema]);
    _realm = Realm(config);
  }

  Future<void> _onFetchDashboardData(
    FetchDashboardDataEvent event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(status: DashboardStatus.loading, isLoadingSync: true));

    // 1. Perform Realm System Data Sync
    await repository.performSystemDataSync(_realm);

    // Stop sync loader
    emit(state.copyWith(isLoadingSync: false));

    final baseUrl = ApiConstants.baseUrl.endsWith('/')
        ? ApiConstants.baseUrl
        : '${ApiConstants.baseUrl}/';
    final membershipBaseUrl = baseUrl;
    final headers = {
      'Content-Type': 'application/json',
      // 'Authorization': 'Bearer ...'
    };

    // 2. Fetch all concurrent APIs
    final results = await Future.wait([
      repository.fetchGlobalNotificationCount(
        baseUrl,
        headers,
        event.lat,
        event.lng,
      ),
      repository.fetchActivePremiumMembership(
        membershipBaseUrl,
        headers,
        event.userId,
      ),
      repository.fetchFriendsList(baseUrl, headers),
      repository.fetchFriendRequests(baseUrl, headers),
      repository.registerFcmToken(baseUrl, headers),
      repository.fetchUserDashboardWorkouts(baseUrl, headers, event.userId),
      repository.fetchClubEvents(baseUrl, headers),
      repository.fetchSnowConditions(baseUrl, headers, event.lat, event.lng),
    ]);

    emit(
      state.copyWith(
        status: DashboardStatus.success,
        unreadCount: results[0] as int,
        isActiveMember: results[1] as bool,
        friendCount: results[2] as int,
        pendingFriendRequests: results[3] as int,
      ),
    );
  }

  @override
  Future<void> close() {
    _realm.close();
    return super.close();
  }
}
