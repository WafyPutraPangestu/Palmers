import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/address/domain/entities/address_entity.dart';
import '../../domain/entities/checkout_entity.dart';
import '../../domain/usecases/calculate_shipping_use_case.dart';
import '../../domain/usecases/process_checkout_use_case.dart';
import '../../domain/usecases/get_checkout_summary_use_case.dart';
import '../../../address/domain/usecases/get_addresses_use_case.dart';
import '../../../cart/domain/usecases/get_cart_items_use_case.dart';
import '../../../../core/usecase/usecase.dart';
import 'checkout_event.dart';
import 'checkout_state.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  final CalculateShippingUseCase calculateShippingUseCase;
  final ProcessCheckoutUseCase processCheckoutUseCase;
  final GetCheckoutSummaryUseCase getCheckoutSummaryUseCase;
  final GetAddressesUseCase getAddressesUseCase;
  final GetCartItemsUseCase getCartItemsUseCase;
  CheckoutBloc({
    required this.calculateShippingUseCase,
    required this.processCheckoutUseCase,
    required this.getCheckoutSummaryUseCase,
    required this.getAddressesUseCase,
    required this.getCartItemsUseCase,
  }) : super(CheckoutInitialState()) {
    on<LoadCheckoutInitialDataEvent>(_onLoadCheckoutInitialData);
    on<SelectAddressEvent>(_onSelectAddress);
    on<CalculateShippingEvent>(_onCalculateShipping);
    on<ProcessCheckoutEvent>(_onProcessCheckout);
    on<RefreshCheckoutEvent>(_onRefreshCheckout);
    on<RefreshAddressesEvent>(_onRefreshAddresses);
  }
  Future<void> _onLoadCheckoutInitialData(
    LoadCheckoutInitialDataEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(const CheckoutLoadingState(type: CheckoutStateType.initial));
    try {
      final addressesResult = await getAddressesUseCase(NoParams());
      if (addressesResult.isLeft()) {
        emit(
          CheckoutErrorState(
            'Gagal memuat alamat pengiriman',
            errorType: CheckoutStateType.initial,
          ),
        );
        return;
      }
      final addresses = addressesResult.fold<List<AddressEntity>>(
        (l) => <AddressEntity>[],
        (r) => r,
      );
      final cartItemsResult = await getCartItemsUseCase(
        GetCartItemsParams(perPage: 15),
      );
      if (cartItemsResult.isLeft()) {
        emit(
          CheckoutErrorState(
            'Gagal memuat item keranjang',
            errorType: CheckoutStateType.initial,
          ),
        );
        return;
      }
      final allCartItems = cartItemsResult.fold((l) => [], (r) => r);
      final selectedItems = allCartItems
          .where((item) => event.selectedCartItemIds.contains(item.id))
          .map((cartItem) => CheckoutItemEntity.fromCartItem(cartItem))
          .toList();
      if (selectedItems.isEmpty) {
        emit(
          CheckoutErrorState(
            'Item yang dipilih tidak ditemukan',
            errorType: CheckoutStateType.initial,
          ),
        );
        return;
      }
      final summary = _calculateSummary(selectedItems);
      final defaultAddress = addresses.isNotEmpty
          ? addresses.firstWhere(
              (addr) => addr.isDefault,
              orElse: () => addresses.first,
            )
          : null;
      emit(
        CheckoutLoadedState(
          items: selectedItems,
          addresses: addresses,
          selectedAddress: defaultAddress,
          summary: summary,
        ),
      );
      if (defaultAddress != null) {
        add(CalculateShippingEvent(addressId: defaultAddress.id));
      }
    } catch (e) {
      emit(
        CheckoutErrorState(
          'Terjadi kesalahan: $e',
          errorType: CheckoutStateType.initial,
        ),
      );
    }
  }

  Future<void> _onSelectAddress(
    SelectAddressEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    if (state is CheckoutLoadedState) {
      final currentState = state as CheckoutLoadedState;

      try {
        final selectedAddress = currentState.addresses.firstWhere(
          (address) => address.id == event.addressId,
        );

        emit(
          currentState.copyWith(
            selectedAddress: selectedAddress,
            clearShipping: true,
          ),
        );

        add(CalculateShippingEvent(addressId: event.addressId));
      } catch (e) {
        try {
          final addressesResult = await getAddressesUseCase(NoParams());

          await addressesResult.fold(
            (failure) async {
              emit(
                CheckoutErrorState(
                  'Gagal memuat alamat: ${failure.message}',
                  errorType: CheckoutStateType.addressSelection,
                  existingData: currentState,
                ),
              );
            },
            (addresses) async {
              final updatedState = currentState.copyWith(addresses: addresses);

              try {
                final selectedAddress = addresses.firstWhere(
                  (address) => address.id == event.addressId,
                );

                emit(
                  updatedState.copyWith(
                    selectedAddress: selectedAddress,
                    clearShipping: true,
                  ),
                );

                add(CalculateShippingEvent(addressId: event.addressId));
              } catch (e) {
                final defaultAddress = addresses.isNotEmpty
                    ? addresses.firstWhere(
                        (addr) => addr.isDefault,
                        orElse: () => addresses.first,
                      )
                    : null;

                emit(
                  updatedState.copyWith(
                    selectedAddress: defaultAddress,
                    clearShipping: true,
                  ),
                );

                if (defaultAddress != null) {
                  add(CalculateShippingEvent(addressId: defaultAddress.id));
                }
              }
            },
          );
        } catch (e) {
          emit(
            CheckoutErrorState(
              'Terjadi kesalahan saat memuat alamat',
              errorType: CheckoutStateType.addressSelection,
              existingData: currentState,
            ),
          );
        }
      }
    }
  }

  Future<void> _onCalculateShipping(
    CalculateShippingEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    if (state is CheckoutLoadedState) {
      final currentState = state as CheckoutLoadedState;
      emit(
        const CheckoutLoadingState(type: CheckoutStateType.shippingCalculation),
      );
      final result = await calculateShippingUseCase(
        CalculateShippingParams(addressId: event.addressId),
      );
      result.fold(
        (failure) {
          emit(
            CheckoutErrorState(
              failure.message,
              errorType: CheckoutStateType.shippingCalculation,
              existingData: currentState,
            ),
          );
        },
        (shipping) {
          emit(currentState.copyWith(shipping: shipping));
        },
      );
    }
  }

  Future<void> _onProcessCheckout(
    ProcessCheckoutEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    if (state is CheckoutLoadedState) {
      final currentState = state as CheckoutLoadedState;
      if (!currentState.canProceedToCheckout) {
        emit(
          CheckoutFailedState(
            'Pastikan alamat dan ongkos kirim sudah dipilih',
            existingData: currentState,
          ),
        );
        return;
      }
      emit(const CheckoutProcessingState());
      final result = await processCheckoutUseCase(
        ProcessCheckoutParams(
          selectedItemIds: event.selectedCartItemIds,
          addressId: event.addressId,
        ),
      );
      result.fold(
        (failure) {
          emit(
            CheckoutFailedState(failure.message, existingData: currentState),
          );
        },
        (checkoutResult) {
          emit(CheckoutSuccessState(result: checkoutResult));
        },
      );
    }
  }

  Future<void> _onRefreshCheckout(
    RefreshCheckoutEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    if (state is CheckoutLoadedState) {
      final currentState = state as CheckoutLoadedState;
      final selectedItemIds = currentState.items
          .map((item) => item.id)
          .toList();
      add(LoadCheckoutInitialDataEvent(selectedCartItemIds: selectedItemIds));
    }
  }

  CheckoutSummaryEntity _calculateSummary(List<CheckoutItemEntity> items) {
    final totalItems = items.length;
    final totalQuantity = items.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );
    final subtotal = items.fold<double>(
      0,
      (sum, item) => sum + item.totalPrice,
    );
    const tax = 0.0;
    final totalPrice = subtotal + tax;
    return CheckoutSummaryEntity(
      totalItems: totalItems,
      totalQuantity: totalQuantity,
      subtotal: subtotal,
      tax: tax,
      totalPrice: totalPrice,
    );
  }

  Future<void> _onRefreshAddresses(
    RefreshAddressesEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    if (state is CheckoutLoadedState) {
      final currentState = state as CheckoutLoadedState;

      try {
        final addressesResult = await getAddressesUseCase(NoParams());

        addressesResult.fold(
          (failure) {
            emit(currentState);
          },
          (addresses) {
            final updatedSelectedAddress = addresses.isNotEmpty
                ? addresses.firstWhere(
                    (addr) => addr.id == currentState.selectedAddress?.id,
                    orElse: () => addresses.firstWhere(
                      (addr) => addr.isDefault,
                      orElse: () => addresses.first,
                    ),
                  )
                : null;

            emit(
              currentState.copyWith(
                addresses: addresses,
                selectedAddress: updatedSelectedAddress,
              ),
            );
          },
        );
      } catch (e) {
        emit(currentState);
      }
    }
  }
}
