import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_address_by_id_use_case.dart';
import 'address_detail_event.dart';
import 'address_detail_state.dart';

class AddressDetailBloc extends Bloc<AddressDetailEvent, AddressDetailState> {
  final GetAddressByIdUseCase getAddressByIdUseCase;

  AddressDetailBloc({required this.getAddressByIdUseCase})
    : super(AddressDetailInitialState()) {
    on<LoadAddressDetailEvent>(_onLoadAddressDetail);
    on<RefreshAddressDetailEvent>(_onRefreshAddressDetail);
  }

  Future<void> _onLoadAddressDetail(
    LoadAddressDetailEvent event,
    Emitter<AddressDetailState> emit,
  ) async {
    emit(AddressDetailLoadingState(id: event.id));

    final result = await getAddressByIdUseCase(
      GetAddressByIdParams(id: event.id),
    );

    result.fold((failure) => emit(AddressDetailErrorState(failure.message)), (
      addressDetail,
    ) {
      emit(AddressDetailLoadedState(addressDetail: addressDetail));
    });
  }

  Future<void> _onRefreshAddressDetail(
    RefreshAddressDetailEvent event,
    Emitter<AddressDetailState> emit,
  ) async {
    add(LoadAddressDetailEvent(id: event.id));
  }
}
