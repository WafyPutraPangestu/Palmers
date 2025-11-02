import 'package:flutter/material.dart';
import 'package:palmers/features/address/presentation/bloc/address_list_bloc.dart';
import 'package:palmers/features/address/presentation/bloc/address_list_event.dart';
import 'package:palmers/features/address/presentation/bloc/address_list_state.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../domain/entities/address_entity.dart';
import '../widgets/address_selection_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddressSelectionPage extends StatefulWidget {
  final int? selectedAddressId;

  const AddressSelectionPage({super.key, this.selectedAddressId});

  @override
  State<AddressSelectionPage> createState() => _AddressSelectionPageState();
}

class _AddressSelectionPageState extends State<AddressSelectionPage> {
  int? selectedAddressId;

  @override
  void initState() {
    super.initState();
    selectedAddressId = widget.selectedAddressId;

    context.read<AddressListBloc>().add(const LoadAddressListEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Pilih Alamat'),
        actions: [
          TextButton.icon(
            onPressed: () async {
              final result = await context.goToAddressUpsert();

              if (result == true && mounted) {
                context.read<AddressListBloc>().add(
                  const LoadAddressListEvent(),
                );
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Tambah'),
          ),
        ],
      ),
      body: BlocBuilder<AddressListBloc, AddressListState>(
        builder: (context, state) {
          if (state is AddressListLoadingState) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is AddressListLoadedState) {
            return _buildContent(state.addresses);
          } else if (state is AddressListErrorState) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${state.message}'),
                  ElevatedButton(
                    onPressed: () {
                      context.read<AddressListBloc>().add(
                        const LoadAddressListEvent(),
                      );
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: _buildConfirmButton(),
    );
  }

  Widget _buildContent(List<AddressEntity> addresses) {
    return Column(
      children: [
        Expanded(
          child: addresses.isEmpty
              ? _buildEmptyState()
              : _buildAddressList(addresses),
        ),
      ],
    );
  }

  Widget _buildAddressList(List<AddressEntity> addresses) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: addresses.length,
      itemBuilder: (context, index) {
        final address = addresses[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AddressSelectionCard(
            address: address,
            isSelected: selectedAddressId == address.id,
            onTap: () {
              setState(() {
                selectedAddressId = address.id;
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_off,
            size: 64,
            color: context.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada alamat tersimpan',
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tambah alamat pengiriman terlebih dahulu',
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.goToAddressUpsert(),
            icon: const Icon(Icons.add_location_alt),
            label: const Text('Tambah Alamat'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: selectedAddressId != null
                ? () => Navigator.of(context).pop(selectedAddressId)
                : null,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Konfirmasi Alamat',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: selectedAddressId != null
                    ? context.colorScheme.onPrimary
                    : context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
