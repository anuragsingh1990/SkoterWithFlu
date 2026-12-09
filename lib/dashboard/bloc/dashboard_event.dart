import 'package:equatable/equatable.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class FetchDashboardDataEvent extends DashboardEvent {
  final String userId;
  final double lat;
  final double lng;

  const FetchDashboardDataEvent({
    required this.userId,
    required this.lat,
    required this.lng,
  });

  @override
  List<Object?> get props => [userId, lat, lng];
}
