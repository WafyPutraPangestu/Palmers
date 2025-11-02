import 'package:equatable/equatable.dart';

abstract class AddressActionEvent extends Equatable {
  const AddressActionEvent();

  @override
  List<Object?> get props => [];
}

class CreateAddressActionEvent extends AddressActionEvent {
  final Map<String, dynamic> addressData;

  const CreateAddressActionEvent({required this.addressData});

  @override
  List<Object?> get props => [addressData];
}

class UpdateAddressActionEvent extends AddressActionEvent {
  final int id;
  final Map<String, dynamic> addressData;

  const UpdateAddressActionEvent({required this.id, required this.addressData});

  @override
  List<Object?> get props => [id, addressData];
}

class DeleteAddressActionEvent extends AddressActionEvent {
  final int id;

  const DeleteAddressActionEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class SetDefaultAddressActionEvent extends AddressActionEvent {
  final int id;

  const SetDefaultAddressActionEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class ResetAddressActionStateEvent extends AddressActionEvent {
  const ResetAddressActionStateEvent();
}
