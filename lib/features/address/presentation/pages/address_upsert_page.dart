import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/router/app_router.dart';
import 'package:palmers/core/router/navigation_helper.dart';
import 'package:palmers/features/address/presentation/bloc/address_list_bloc.dart';
import 'package:palmers/features/address/presentation/bloc/address_list_event.dart';
import '../../../../core/extensions/context_extension.dart';
import '../bloc/address_action_bloc.dart';
import '../bloc/address_detail_bloc.dart';
import '../bloc/address_action_event.dart';
import '../bloc/address_action_state.dart';
import '../bloc/address_detail_event.dart';
import '../bloc/address_detail_state.dart';
import '../widgets/address_form.dart';
import '../widgets/address_form_loading.dart';

class AddressUpsertPage extends StatefulWidget {
  final int? addressId;

  const AddressUpsertPage({super.key, this.addressId});

  @override
  State<AddressUpsertPage> createState() => _AddressUpsertPageState();
}

class _AddressUpsertPageState extends State<AddressUpsertPage>
    with ErrorHandlerMixin {
  bool get isEditing => widget.addressId != null;

  Map<String, List<String>>? _validationErrors;
  String? _generalErrorMessage;

  @override
  void initState() {
    super.initState();

    // Reset AddressActionBloc state saat masuk ke page
    context.read<AddressActionBloc>().add(const ResetAddressActionStateEvent());

    if (isEditing) {
      context.read<AddressDetailBloc>().add(
        LoadAddressDetailEvent(id: widget.addressId!),
      );
    }
  }

  void _handleValidationError(AddressActionValidationErrorState state) {
    setState(() {
      _validationErrors = state.errors;
      _generalErrorMessage = null;
    });
  }

  void _handleGeneralError(String message) {
    setState(() {
      _generalErrorMessage = message;
      _validationErrors = null;
    });
  }

  void _clearErrors() {
    setState(() {
      _validationErrors = null;
      _generalErrorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Alamat' : 'Tambah Alamat'),
        backgroundColor: context.colorScheme.primary,
        foregroundColor: context.colorScheme.onPrimary,
        elevation: 0,
      ),
      body: BlocListener<AddressActionBloc, AddressActionState>(
        listener: (context, state) {
          if (state is AddressActionSuccessState) {
            if (state.actionType == AddressActionType.create) {
              context.read<AddressListBloc>().add(const LoadAddressListEvent());
              context.showSuccessSnackBar('Alamat berhasil ditambahkan');
            } else if (state.actionType == AddressActionType.update) {
              context.read<AddressListBloc>().add(const LoadAddressListEvent());
              context.showSuccessSnackBar('Alamat berhasil diperbarui');
            }

            NavigationHelper.pop(true);
          } else if (state is AddressActionValidationErrorState) {
            if (state.actionType == AddressActionType.create ||
                state.actionType == AddressActionType.update) {
              _handleValidationError(state);
            }
          } else if (state is AddressActionErrorState) {
            if (state.actionType == AddressActionType.create ||
                state.actionType == AddressActionType.update) {
              _handleGeneralError(state.message);
            }
          }
        },
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        Expanded(child: !isEditing ? _buildCreateForm() : _buildEditForm()),
      ],
    );
  }

  Widget _buildCreateForm() {
    return BlocBuilder<AddressActionBloc, AddressActionState>(
      builder: (context, addressActionState) {
        final bool isLoading =
            addressActionState is AddressActionLoadingState &&
            addressActionState.type == AddressActionType.create;

        return AddressForm(
          onSubmit: (addressData) {
            _clearErrors();
            context.read<AddressActionBloc>().add(
              CreateAddressActionEvent(addressData: addressData),
            );
            context.read<AddressListBloc>().add(const LoadAddressListEvent());
          },
          isLoading: isLoading,
          validationErrors: _validationErrors,
        );
      },
    );
  }

  Widget _buildEditForm() {
    return BlocBuilder<AddressDetailBloc, AddressDetailState>(
      builder: (context, state) {
        return switch (state) {
          AddressDetailInitialState() => const AddressFormLoading(),
          AddressDetailLoadingState() => const AddressFormLoading(),
          AddressDetailLoadedState() =>
            BlocBuilder<AddressActionBloc, AddressActionState>(
              builder: (context, addressActionState) {
                final bool isLoading =
                    addressActionState is AddressActionLoadingState &&
                    addressActionState.type == AddressActionType.update;

                return AddressForm(
                  initialData: _mapAddressDetailToFormData(state.addressDetail),
                  onSubmit: (addressData) {
                    _clearErrors();
                    context.read<AddressActionBloc>().add(
                      UpdateAddressActionEvent(
                        id: widget.addressId!,
                        addressData: addressData,
                      ),
                    );
                  },
                  isLoading: isLoading,
                  validationErrors: _validationErrors,
                );
              },
            ),
          AddressDetailErrorState() => getErrorWidgetFromMessage(
            state.message,
            onRetry: () => context.read<AddressDetailBloc>().add(
              LoadAddressDetailEvent(id: widget.addressId!),
            ),
            showBackButton: true,
          ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }

  Map<String, dynamic> _mapAddressDetailToFormData(dynamic addressDetail) {
    return {
      'label': addressDetail.label,
      'street_address': addressDetail.streetAddress,
      'city': addressDetail.city,
      'state': addressDetail.state,
      'postal_code': addressDetail.postalCode,
      'country': addressDetail.country,
      'latitude': addressDetail.latitude,
      'longitude': addressDetail.longitude,
      'place_id': addressDetail.placeId,
      'is_default': addressDetail.isDefault,
    };
  }
}
