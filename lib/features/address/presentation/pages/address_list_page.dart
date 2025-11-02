import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/widgets/app_animated_sliver_list.dart';
import 'package:palmers/core/widgets/app_empty_state_widget.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import '../../../../core/extensions/context_extension.dart';
import '../bloc/address_list_bloc.dart';
import '../bloc/address_list_event.dart';
import '../bloc/address_list_state.dart';
import '../bloc/address_action_bloc.dart';
import '../bloc/address_action_event.dart';
import '../bloc/address_action_state.dart';
import '../widgets/address_list_item.dart';
import '../widgets/address_list_skeleton.dart';

class AddressListPage extends StatefulWidget {
  const AddressListPage({super.key});

  @override
  State<AddressListPage> createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    context.read<AddressListBloc>().add(const LoadAddressListEvent());
    _fadeController.forward();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: context.read<AddressListBloc>()),
        BlocProvider.value(value: context.read<AddressActionBloc>()),
      ],
      child: MultiBlocListener(
        listeners: [
          // Listener untuk AddressActionBloc
          BlocListener<AddressActionBloc, AddressActionState>(
            listener: (context, state) {
              if (state is AddressActionSuccessState) {
                context.showSuccessSnackBar(state.message);
                // Refresh address list setelah aksi berhasil
                context.read<AddressListBloc>().add(
                  const UpdateAddressListAfterActionEvent(),
                );
              } else if (state is AddressActionErrorState) {
                context.showErrorSnackBar(state.message);
              }
            },
          ),
        ],
        child: Scaffold(
          backgroundColor: context.colorScheme.surface,
          body: CustomScrollView(
            controller: _scrollController,
            slivers: [
              AppSliverAppBar(
                title: 'Alamat Saya',
                titleAnimation: _fadeAnimation,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => context.goToAddressUpsert(),
                    tooltip: 'Tambah Alamat',
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              _buildAddressContent(),
            ],
          ),
          floatingActionButton: _buildFloatingActionButton(),
        ),
      ),
    );
  }

  Widget _buildAddressContent() {
    return BlocBuilder<AddressListBloc, AddressListState>(
      builder: (context, state) {
        return switch (state) {
          AddressListInitialState() => _buildLoadingSkeleton(),
          AddressListLoadingState() => _buildLoadingSkeleton(),
          AddressListLoadedState() => _buildLoadedContent(state),
          AddressListErrorState() => _buildErrorContent(state),
          _ => _buildLoadingSkeleton(),
        };
      },
    );
  }

  Widget _buildLoadedContent(AddressListLoadedState state) {
    if (state.addresses.isEmpty) {
      return _buildEmptyState().toSliver();
    }

    return AppAnimatedSliverList(
      items: state.addresses,
      itemBuilder: (address, index) => AddressListItem(
        address: address,
        onTap: () => _showAddressOptions(address.id),
        onSetDefault: address.isDefault
            ? null
            : () => _setDefaultAddress(address.id),
        onEdit: () => context.goToAddressUpsert(addressId: address.id),
        onDelete: () => _deleteAddress(address.id),
      ),
    );
  }

  AppEmptyStateWidget _buildEmptyState() {
    return AppEmptyStateWidget(
      type: EmptyStateType.general,
      title: 'Belum Ada Alamat',
      message: 'Tambahkan alamat untuk memudahkan pengiriman pesanan Anda',
      buttonText: 'Tambah Alamat',
      onAction: () => context.goToAddressUpsert(),
      customIcon: Icon(
        Icons.location_on_outlined,
        size: 64,
        color: context.colorScheme.primary,
      ),
    );
  }

  Widget _buildErrorContent(AddressListErrorState state) {
    return getErrorSliverFromMessage(
      state.message,
      onRetry: _refreshAddresses,
      showBackButton: false,
    );
  }

  Widget _buildLoadingSkeleton() {
    return const AddressListSkeleton();
  }

  Widget _buildFloatingActionButton() {
    return BlocBuilder<AddressListBloc, AddressListState>(
      builder: (context, state) {
        if (state is AddressListLoadedState && state.addresses.isNotEmpty) {
          return FloatingActionButton(
            onPressed: () => context.goToAddressUpsert(),
            tooltip: 'Tambah Alamat',
            child: const Icon(Icons.add),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  void _showAddressOptions(int addressId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => AddressOptionsBottomSheet(
        onEdit: () {
          Navigator.pop(context);
          context.goToAddressUpsert(addressId: addressId);
        },
        onSetDefault: () {
          Navigator.pop(context);
          _setDefaultAddress(addressId);
        },
        onDelete: () {
          Navigator.pop(context);
          _deleteAddress(addressId);
        },
      ),
    );
  }

  void _setDefaultAddress(int addressId) {
    context.read<AddressActionBloc>().add(
      SetDefaultAddressActionEvent(id: addressId),
    );
  }

  void _deleteAddress(int addressId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Alamat'),
        content: const Text('Apakah Anda yakin ingin menghapus alamat ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AddressActionBloc>().add(
                DeleteAddressActionEvent(id: addressId),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _refreshAddresses() {
    context.read<AddressListBloc>().add(const RefreshAddressListEvent());
  }
}

class AddressOptionsBottomSheet extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;

  const AddressOptionsBottomSheet({
    super.key,
    required this.onEdit,
    required this.onSetDefault,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.colorScheme.onSurfaceVariant.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Pilih Aksi',
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit Alamat'),
            onTap: onEdit,
          ),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text('Jadikan Default'),
            onTap: onSetDefault,
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text(
              'Hapus Alamat',
              style: TextStyle(color: Colors.red),
            ),
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}
