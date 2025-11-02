import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/errors/failure.dart';
import '../../domain/usecases/create_address_use_case.dart';
import '../../domain/usecases/update_address_use_case.dart';
import '../../domain/usecases/delete_address_use_case.dart';
import '../../domain/usecases/set_default_address_use_case.dart';
import 'address_action_event.dart';
import 'address_action_state.dart';

class AddressActionBloc extends Bloc<AddressActionEvent, AddressActionState> {
  final CreateAddressUseCase createAddressUseCase;
  final UpdateAddressUseCase updateAddressUseCase;
  final DeleteAddressUseCase deleteAddressUseCase;
  final SetDefaultAddressUseCase setDefaultAddressUseCase;

  AddressActionBloc({
    required this.createAddressUseCase,
    required this.updateAddressUseCase,
    required this.deleteAddressUseCase,
    required this.setDefaultAddressUseCase,
  }) : super(AddressActionInitialState()) {
    on<CreateAddressActionEvent>(_onCreateAddress);
    on<UpdateAddressActionEvent>(_onUpdateAddress);
    on<DeleteAddressActionEvent>(_onDeleteAddress);
    on<SetDefaultAddressActionEvent>(_onSetDefaultAddress);
    on<ResetAddressActionStateEvent>(_onResetState);
  }

  Future<void> _onCreateAddress(
    CreateAddressActionEvent event,
    Emitter<AddressActionState> emit,
  ) async {
    emit(AddressActionLoadingState(type: AddressActionType.create));

    final result = await createAddressUseCase(
      CreateAddressParams(addressData: event.addressData),
    );

    result.fold(
      (failure) {
        if (failure is ValidationFailure) {
          emit(
            AddressActionValidationErrorState(
              failure.message,
              errors: failure.errors,
              actionType: AddressActionType.create,
            ),
          );
        } else {
          emit(
            AddressActionErrorState(
              failure.message,
              actionType: AddressActionType.create,
            ),
          );
        }
      },
      (createdAddress) {
        emit(
          AddressActionSuccessState(
            message: 'Alamat berhasil ditambahkan',
            actionType: AddressActionType.create,
            data: createdAddress,
          ),
        );
      },
    );
  }

  Future<void> _onUpdateAddress(
    UpdateAddressActionEvent event,
    Emitter<AddressActionState> emit,
  ) async {
    emit(AddressActionLoadingState(type: AddressActionType.update));

    final result = await updateAddressUseCase(
      UpdateAddressParams(id: event.id, addressData: event.addressData),
    );

    result.fold(
      (failure) {
        if (failure is ValidationFailure) {
          emit(
            AddressActionValidationErrorState(
              failure.message,
              errors: failure.errors,
              actionType: AddressActionType.update,
            ),
          );
        } else {
          emit(
            AddressActionErrorState(
              failure.message,
              actionType: AddressActionType.update,
            ),
          );
        }
      },
      (updatedAddress) {
        emit(
          AddressActionSuccessState(
            message: 'Alamat berhasil diperbarui',
            actionType: AddressActionType.update,
            data: updatedAddress,
          ),
        );
      },
    );
  }

  Future<void> _onDeleteAddress(
    DeleteAddressActionEvent event,
    Emitter<AddressActionState> emit,
  ) async {
    emit(AddressActionLoadingState(type: AddressActionType.delete));

    final result = await deleteAddressUseCase(
      DeleteAddressParams(id: event.id),
    );

    result.fold(
      (failure) {
        emit(
          AddressActionErrorState(
            failure.message,
            actionType: AddressActionType.delete,
          ),
        );
      },
      (success) {
        if (success) {
          emit(
            AddressActionSuccessState(
              message: 'Alamat berhasil dihapus',
              actionType: AddressActionType.delete,
              data: event.id,
            ),
          );
        }
      },
    );
  }

  Future<void> _onSetDefaultAddress(
    SetDefaultAddressActionEvent event,
    Emitter<AddressActionState> emit,
  ) async {
    emit(AddressActionLoadingState(type: AddressActionType.setDefault));

    final result = await setDefaultAddressUseCase(
      SetDefaultAddressParams(id: event.id),
    );

    result.fold(
      (failure) {
        emit(
          AddressActionErrorState(
            failure.message,
            actionType: AddressActionType.setDefault,
          ),
        );
      },
      (updatedAddress) {
        emit(
          AddressActionSuccessState(
            message: 'Alamat default berhasil diatur',
            actionType: AddressActionType.setDefault,
            data: updatedAddress,
          ),
        );
      },
    );
  }

  void _onResetState(
    ResetAddressActionStateEvent event,
    Emitter<AddressActionState> emit,
  ) {
    emit(AddressActionInitialState());
  }
}
