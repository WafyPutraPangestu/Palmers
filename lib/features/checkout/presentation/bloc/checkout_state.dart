// features/checkout/presentation/bloc/checkout_state.dart
import 'package:equatable/equatable.dart';
import '../../domain/entities/checkout_entity.dart';
import '../../../address/domain/entities/address_entity.dart';

abstract class CheckoutState extends Equatable {
  const CheckoutState();

  @override
  List<Object?> get props => [];
}

class CheckoutInitialState extends CheckoutState {}

class CheckoutLoadingState extends CheckoutState {
  final CheckoutStateType type;

  const CheckoutLoadingState({this.type = CheckoutStateType.initial});

  @override
  List<Object?> get props => [type];
}

class CheckoutLoadedState extends CheckoutState {
  final List<CheckoutItemEntity> items;
  final List<AddressEntity> addresses;
  final AddressEntity? selectedAddress;
  final ShippingEntity? shipping;
  final CheckoutSummaryEntity summary;

  const CheckoutLoadedState({
    required this.items,
    required this.addresses,
    this.selectedAddress,
    this.shipping,
    required this.summary,
  });

  CheckoutLoadedState copyWith({
    List<CheckoutItemEntity>? items,
    List<AddressEntity>? addresses,
    AddressEntity? selectedAddress,
    ShippingEntity? shipping,
    CheckoutSummaryEntity? summary,
    bool clearSelectedAddress = false,
    bool clearShipping = false,
  }) {
    return CheckoutLoadedState(
      items: items ?? this.items,
      addresses: addresses ?? this.addresses,
      selectedAddress: clearSelectedAddress
          ? null
          : (selectedAddress ?? this.selectedAddress),
      shipping: clearShipping ? null : (shipping ?? this.shipping),
      summary: summary ?? this.summary,
    );
  }

  bool get canProceedToCheckout =>
      selectedAddress != null && shipping != null && items.isNotEmpty;

  double get totalAmountWithShipping {
    final shippingCost = shipping?.cost ?? 0.0;
    return summary.totalPrice + shippingCost;
  }

  @override
  List<Object?> get props => [
    items,
    addresses,
    selectedAddress,
    shipping,
    summary,
  ];
}

class CheckoutErrorState extends CheckoutState {
  final String message;
  final CheckoutStateType errorType;
  final CheckoutLoadedState? existingData;

  const CheckoutErrorState(
    this.message, {
    this.errorType = CheckoutStateType.initial,
    this.existingData,
  });

  @override
  List<Object?> get props => [message, errorType, existingData];
}

class CheckoutProcessingState extends CheckoutState {
  const CheckoutProcessingState();
}

class CheckoutSuccessState extends CheckoutState {
  final CheckoutResultEntity result;

  const CheckoutSuccessState({required this.result});

  @override
  List<Object?> get props => [result];
}

class CheckoutFailedState extends CheckoutState {
  final String message;
  final CheckoutLoadedState? existingData;

  const CheckoutFailedState(this.message, {this.existingData});

  @override
  List<Object?> get props => [message, existingData];
}

enum CheckoutStateType {
  initial,
  addressSelection,
  shippingCalculation,
  processing,
}
