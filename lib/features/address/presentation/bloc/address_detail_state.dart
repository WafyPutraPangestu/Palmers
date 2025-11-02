import 'package:equatable/equatable.dart';
import '../../domain/entities/address_detail_entity.dart';

abstract class AddressDetailState extends Equatable {
  const AddressDetailState();

  @override
  List<Object?> get props => [];
}

class AddressDetailInitialState extends AddressDetailState {}

class AddressDetailLoadingState extends AddressDetailState {
  final int id;

  const AddressDetailLoadingState({required this.id});

  @override
  List<Object?> get props => [id];
}

class AddressDetailLoadedState extends AddressDetailState {
  final AddressDetailEntity addressDetail;

  const AddressDetailLoadedState({required this.addressDetail});

  AddressDetailLoadedState copyWith({AddressDetailEntity? addressDetail}) {
    return AddressDetailLoadedState(
      addressDetail: addressDetail ?? this.addressDetail,
    );
  }

  @override
  List<Object?> get props => [addressDetail];
}

class AddressDetailErrorState extends AddressDetailState {
  final String message;

  const AddressDetailErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
