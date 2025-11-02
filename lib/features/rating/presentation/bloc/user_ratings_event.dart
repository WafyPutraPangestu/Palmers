import 'package:equatable/equatable.dart';

abstract class UserRatingsEvent extends Equatable {
  const UserRatingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserRatingsEvent extends UserRatingsEvent {
  final bool refresh;
  final int perPage;

  const LoadUserRatingsEvent({this.refresh = false, this.perPage = 15});

  @override
  List<Object?> get props => [refresh, perPage];
}

class LoadMoreUserRatingsEvent extends UserRatingsEvent {}

class RefreshUserRatingsEvent extends UserRatingsEvent {
  final int perPage;

  const RefreshUserRatingsEvent({this.perPage = 15});

  @override
  List<Object?> get props => [perPage];
}
