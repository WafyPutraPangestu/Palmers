import 'package:equatable/equatable.dart';
import '../../domain/entities/address_entity.dart';

abstract class AddressListState extends Equatable {
  const AddressListState();

  @override
  List<Object?> get props => [];
}

class AddressListInitialState extends AddressListState {}

class AddressListLoadingState extends AddressListState {}

class AddressListLoadedState extends AddressListState {
  final List<AddressEntity> addresses;

  const AddressListLoadedState({required this.addresses});

  @override
  List<Object?> get props => [addresses];
}

class AddressListErrorState extends AddressListState {
  final String message;

  const AddressListErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
