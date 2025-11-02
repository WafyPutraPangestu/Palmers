import 'package:equatable/equatable.dart';

abstract class AddressDetailEvent extends Equatable {
  const AddressDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadAddressDetailEvent extends AddressDetailEvent {
  final int id;

  const LoadAddressDetailEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class RefreshAddressDetailEvent extends AddressDetailEvent {
  final int id;

  const RefreshAddressDetailEvent({required this.id});

  @override
  List<Object?> get props => [id];
}
