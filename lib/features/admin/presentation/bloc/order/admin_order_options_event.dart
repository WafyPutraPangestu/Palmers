import 'package:equatable/equatable.dart';

abstract class AdminOrderOptionsEvent extends Equatable {
  const AdminOrderOptionsEvent();

  @override
  List<Object?> get props => [];
}

class LoadStatusOptionsEvent extends AdminOrderOptionsEvent {}

class LoadUserOptionsEvent extends AdminOrderOptionsEvent {}

class LoadAllOptionsEvent extends AdminOrderOptionsEvent {}
