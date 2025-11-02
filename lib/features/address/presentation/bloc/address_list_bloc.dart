import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_addresses_use_case.dart';
import '../../../../core/usecase/usecase.dart';
import 'address_list_event.dart';
import 'address_list_state.dart';

class AddressListBloc extends Bloc<AddressListEvent, AddressListState> {
  final GetAddressesUseCase getAddressesUseCase;

  AddressListBloc({required this.getAddressesUseCase})
    : super(AddressListInitialState()) {
    on<LoadAddressListEvent>(_onLoadAddressList);
    on<RefreshAddressListEvent>(_onRefreshAddressList);
    on<UpdateAddressListAfterActionEvent>(_onUpdateAddressListAfterAction);
  }

  Future<void> _onLoadAddressList(
    LoadAddressListEvent event,
    Emitter<AddressListState> emit,
  ) async {
    emit(AddressListLoadingState());

    final result = await getAddressesUseCase(NoParams());

    result.fold(
      (failure) {
        emit(AddressListErrorState(failure.message));
      },
      (addresses) {
        emit(AddressListLoadedState(addresses: addresses));
      },
    );
  }

  Future<void> _onRefreshAddressList(
    RefreshAddressListEvent event,
    Emitter<AddressListState> emit,
  ) async {
    add(const LoadAddressListEvent());
  }

  Future<void> _onUpdateAddressListAfterAction(
    UpdateAddressListAfterActionEvent event,
    Emitter<AddressListState> emit,
  ) async {
    add(const LoadAddressListEvent());
  }
}
