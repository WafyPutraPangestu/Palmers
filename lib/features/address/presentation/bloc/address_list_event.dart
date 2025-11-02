import 'package:equatable/equatable.dart';

abstract class AddressListEvent extends Equatable {
  const AddressListEvent();

  @override
  List<Object?> get props => [];
}

class LoadAddressListEvent extends AddressListEvent {
  const LoadAddressListEvent();
}

class RefreshAddressListEvent extends AddressListEvent {
  const RefreshAddressListEvent();
}

class UpdateAddressListAfterActionEvent extends AddressListEvent {
  const UpdateAddressListAfterActionEvent();
}
