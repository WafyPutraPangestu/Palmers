// features/checkout/presentation/bloc/checkout_event.dart
import 'package:equatable/equatable.dart';

abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

class LoadCheckoutInitialDataEvent extends CheckoutEvent {
  final List<int> selectedCartItemIds;

  const LoadCheckoutInitialDataEvent({required this.selectedCartItemIds});

  @override
  List<Object?> get props => [selectedCartItemIds];
}

class SelectAddressEvent extends CheckoutEvent {
  final int addressId;

  const SelectAddressEvent({required this.addressId});

  @override
  List<Object?> get props => [addressId];
}

class CalculateShippingEvent extends CheckoutEvent {
  final int addressId;

  const CalculateShippingEvent({required this.addressId});

  @override
  List<Object?> get props => [addressId];
}

class ProcessCheckoutEvent extends CheckoutEvent {
  final List<int> selectedCartItemIds;
  final int addressId;

  const ProcessCheckoutEvent({
    required this.selectedCartItemIds,
    required this.addressId,
  });

  @override
  List<Object?> get props => [selectedCartItemIds, addressId];
}

class RefreshCheckoutEvent extends CheckoutEvent {
  const RefreshCheckoutEvent();
}

class RefreshAddressesEvent extends CheckoutEvent {
  const RefreshAddressesEvent();
}
