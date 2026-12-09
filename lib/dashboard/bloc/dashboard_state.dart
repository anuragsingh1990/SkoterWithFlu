import 'package:equatable/equatable.dart';

enum DashboardStatus { initial, loading, success, failure }

class DashboardState extends Equatable {
  final DashboardStatus status;
  final bool isLoadingSync;
  final int unreadCount;
  final bool isActiveMember;
  final int friendCount;
  final int pendingFriendRequests;

  const DashboardState({
    this.status = DashboardStatus.initial,
    this.isLoadingSync = false,
    this.unreadCount = 0,
    this.isActiveMember = false,
    this.friendCount = 0,
    this.pendingFriendRequests = 0,
  });

  DashboardState copyWith({
    DashboardStatus? status,
    bool? isLoadingSync,
    int? unreadCount,
    bool? isActiveMember,
    int? friendCount,
    int? pendingFriendRequests,
  }) {
    return DashboardState(
      status: status ?? this.status,
      isLoadingSync: isLoadingSync ?? this.isLoadingSync,
      unreadCount: unreadCount ?? this.unreadCount,
      isActiveMember: isActiveMember ?? this.isActiveMember,
      friendCount: friendCount ?? this.friendCount,
      pendingFriendRequests: pendingFriendRequests ?? this.pendingFriendRequests,
    );
  }

  @override
  List<Object?> get props => [
        status,
        isLoadingSync,
        unreadCount,
        isActiveMember,
        friendCount,
        pendingFriendRequests,
      ];
}
