import 'package:equatable/equatable.dart';

enum ApiStatus { initial, loading, success, failure }

class ApiState<T> extends Equatable {
  final ApiStatus status;
  final T? data;
  final String? message;

  const ApiState({
    this.status = ApiStatus.initial,
    this.data,
    this.message,
  });

  bool get isInitial => status == ApiStatus.initial;
  bool get isLoading => status == ApiStatus.loading;
  bool get isSuccess => status == ApiStatus.success;
  bool get isFailure => status == ApiStatus.failure;

  ApiState<T> copyWith({
    ApiStatus? status,
    T? data,
    String? message,
  }) {
    return ApiState<T>(
      status: status ?? this.status,
      data: data ?? this.data,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, data, message];
}
