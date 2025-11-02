import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/widgets/app_animated_sliver_list.dart';
import 'package:palmers/core/widgets/app_empty_state_widget.dart';
import 'package:palmers/core/widgets/app_filter_chips.dart';
import 'package:palmers/core/widgets/app_scroll_to_top_button.dart';
import 'package:palmers/core/widgets/app_search_and_filter_container.dart';
import 'package:palmers/core/widgets/app_search_bar.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_event.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_state.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_options_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_options_event.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_options_state.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_statistics_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_statistics_event.dart';
import 'package:palmers/features/admin/presentation/widgets/export_loading_overlay.dart';
import 'package:palmers/features/admin/presentation/widgets/order/admin_order_list_item.dart';
import 'package:palmers/features/admin/presentation/widgets/order/admin_order_list_skeleton.dart';
import 'package:palmers/features/admin/presentation/widgets/order/admin_order_date_filter.dart';

class AdminOrderListPage extends StatefulWidget {
  const AdminOrderListPage({super.key});

  @override
  State<AdminOrderListPage> createState() => _AdminOrderListPageState();
}

class _AdminOrderListPageState extends State<AdminOrderListPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  Timer? _debounce;
  bool _isSearchVisible = false;
  String? _statusFilter;
  String? _dateFromFilter;
  String? _dateToFilter;
  int? _userFilter;
  bool _isCurrentlyExporting = false;

  static final List<FilterOption<String?>> _statusFilterOptions = [
    FilterOption(label: 'Semua Status', value: null, icon: Icons.apps),
    FilterOption(
      label: 'Menunggu Pembayaran',
      value: 'pending',
      icon: Icons.pending,
    ),
    FilterOption(label: 'Sudah Dibayar', value: 'paid', icon: Icons.payment),
    FilterOption(
      label: 'Sedang Diproses',
      value: 'processing',
      icon: Icons.settings,
    ),
    FilterOption(
      label: 'Sedang Dikirim',
      value: 'shipped',
      icon: Icons.local_shipping,
    ),
    FilterOption(
      label: 'Sudah Diterima',
      value: 'delivered',
      icon: Icons.check_circle,
    ),
    FilterOption(label: 'Dibatalkan', value: 'cancelled', icon: Icons.cancel),
    FilterOption(label: 'Gagal', value: 'failed', icon: Icons.error),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeAnimations();

    context.read<AdminOrderBloc>().add(
      const LoadAdminOrdersEvent(refresh: true),
    );

    context.read<AdminOrderOptionsBloc>().add(LoadAllOptionsEvent());

    _fadeController.forward();
    _slideController.forward();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.elasticOut),
        );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<AdminOrderBloc>().add(LoadMoreAdminOrdersEvent());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  void _onSearch(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<AdminOrderBloc>().add(
        LoadAdminOrdersEvent(
          refresh: true,
          search: query.isEmpty ? null : query,
          status: _statusFilter,
          dateFrom: _dateFromFilter,
          dateTo: _dateToFilter,
          userId: _userFilter,
        ),
      );
    });
  }

  void _applyFilters() {
    context.read<AdminOrderBloc>().add(
      LoadAdminOrdersEvent(
        refresh: true,
        search: _searchController.text.isEmpty ? null : _searchController.text,
        status: _statusFilter,
        dateFrom: _dateFromFilter,
        dateTo: _dateToFilter,
        userId: _userFilter,
      ),
    );
  }

  void _onDateRangeSelected(String? dateFrom, String? dateTo) {
    setState(() {
      _dateFromFilter = dateFrom;
      _dateToFilter = dateTo;
    });
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: Stack(
        children: [
          MultiBlocListener(
            listeners: [
              BlocListener<AdminOrderBloc, AdminOrderState>(
                listener: (context, state) {
                  if (state is AdminOrderErrorState) {
                    _isCurrentlyExporting = false;
                    context.showErrorSnackBar(state.message);
                  } else if (state is AdminOrderActionSuccessState) {
                    _isCurrentlyExporting = false;
                    context.showSuccessSnackBar(state.message);
                  } else if (state is AdminOrderLoadingState &&
                      _isCurrentlyExporting) {}
                },
              ),
            ],
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                AppSliverAppBar(
                  title: 'Kelola Pesanan',
                  titleAnimation: _fadeAnimation,
                  actions: [
                    IconButton(
                      icon: Icon(_isSearchVisible ? Icons.close : Icons.search),
                      onPressed: _toggleSearch,
                      tooltip: _isSearchVisible
                          ? 'Tutup Pencarian'
                          : 'Cari Pesanan',
                    ),
                    PopupMenuButton<String>(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.file_download,
                          color: context.colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      tooltip: 'Export Data',
                      onSelected: _handleExportAction,
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'export_pdf',
                          child: Row(
                            children: [
                              Icon(Icons.picture_as_pdf),
                              SizedBox(width: 8),
                              Text('Export PDF'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'statistics',
                          child: Row(
                            children: [
                              Icon(Icons.analytics),
                              SizedBox(width: 8),
                              Text('Lihat Statistik'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                  ],
                ),

                AppSearchAndFilterContainer(
                  isVisible: _isSearchVisible,
                  slideAnimation: _slideAnimation,
                  searchField: AppSearchBar(
                    controller: _searchController,
                    hintText:
                        'Cari pesanan, nomor order, atau nama customer...',
                    onChanged: _onSearch,
                    onClear: () => _onSearch(''),
                  ),
                  filterSection: _buildFilterSection(),
                ),

                _buildOrderContent(),
              ],
            ),
          ),

          BlocBuilder<AdminOrderBloc, AdminOrderState>(
            builder: (context, state) {
              final isExporting =
                  state is AdminOrderLoadingState && _isCurrentlyExporting;

              return ExportLoadingOverlay(
                isVisible: isExporting,
                message: 'Sedang membuat PDF...',
              );
            },
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildFilterSection() {
    return Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.filter_list,
              size: 20,
              color: context.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppFilterChips<String?>(
                options: _statusFilterOptions,
                selectedValue: _statusFilter,
                onChanged: (value) {
                  setState(() {
                    _statusFilter = value;
                  });
                  _applyFilters();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        AdminOrderDateFilter(
          dateFrom: _dateFromFilter,
          dateTo: _dateToFilter,
          onDateRangeSelected: _onDateRangeSelected,
        ),

        BlocBuilder<AdminOrderOptionsBloc, AdminOrderOptionsState>(
          builder: (context, state) {
            if (state is AdminOrderOptionsLoadedState &&
                state.userOptions != null) {
              return _buildUserFilter(state.userOptions!);
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildUserFilter(List<Map<String, dynamic>> userOptions) {
    final List<FilterOption<int?>> userFilterOptions = [
      FilterOption(label: 'Semua Customer', value: null, icon: Icons.people),
      ...userOptions.map(
        (user) => FilterOption<int?>(
          label: user['name'] ?? 'Unknown',
          value: user['id'] as int?,
          icon: Icons.person,
        ),
      ),
    ];

    return Column(
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.person,
              size: 20,
              color: context.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppFilterChips<int?>(
                options: userFilterOptions,
                selectedValue: _userFilter,
                onChanged: (value) {
                  setState(() {
                    _userFilter = value;
                  });
                  _applyFilters();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderContent() {
    return BlocBuilder<AdminOrderBloc, AdminOrderState>(
      builder: (context, state) {
        return switch (state) {
          AdminOrderInitialState() => const AdminOrderListSkeleton(),
          AdminOrderLoadingState() => const AdminOrderListSkeleton(),
          AdminOrderLoadedState() => _buildLoadedContent(state),
          AdminOrderErrorState() => _buildErrorContent(state),
          AdminOrderActionSuccessState() =>
            _buildLoadedContentFromPreviousState(),
          _ => const AdminOrderListSkeleton(),
        };
      },
    );
  }

  Widget _buildLoadedContentFromPreviousState() {
    final bloc = context.read<AdminOrderBloc>();
    final previousState = bloc.state;

    if (previousState is AdminOrderLoadedState) {
      return _buildLoadedContent(previousState);
    }

    return const AdminOrderListSkeleton();
  }

  Widget _buildLoadedContent(AdminOrderLoadedState state) {
    if (state.orders.isEmpty) {
      return _buildEmptyState().toSliver();
    }

    return AppAnimatedSliverList(
      items: state.orders,
      isLoading: state.isLoadingMore,
      skeletonBuilder: () => const AdminOrderListItemSkeleton(),
      skeletonCount: 3,
      itemBuilder: (order, index) => AdminOrderListItem(
        order: order,
        onTap: () => _goToOrderDetail(order.id.toString()),
        onStatusUpdate: (newStatus) =>
            _updateOrderStatus(order.id.toString(), newStatus),
      ),
    );
  }

  AppEmptyStateWidget _buildEmptyState() {
    final String? searchQuery = _searchController.text.isEmpty
        ? null
        : _searchController.text;
    final bool hasActiveFilters =
        _statusFilter != null ||
        _dateFromFilter != null ||
        _dateToFilter != null ||
        _userFilter != null;

    if (searchQuery != null) {
      return AppEmptyStateWidget.search(
        query: searchQuery,
        onClearSearch: () {
          _searchController.clear();
          _onSearch('');
        },
        onRefresh: _refreshOrders,
      );
    } else if (hasActiveFilters) {
      return AppEmptyStateWidget.filter(
        onClearFilters: () {
          setState(() {
            _statusFilter = null;
            _dateFromFilter = null;
            _dateToFilter = null;
            _userFilter = null;
          });
          context.read<AdminOrderBloc>().add(
            const LoadAdminOrdersEvent(refresh: true),
          );
        },
        onRefresh: _refreshOrders,
      );
    } else {
      return AppEmptyStateWidget(
        type: EmptyStateType.general,
        title: 'Belum Ada Pesanan',
        message: 'Pesanan dari customer akan muncul di sini.',
        buttonText: 'Refresh',
        onAction: _refreshOrders,
        customIcon: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.shopping_cart_outlined,
            size: 48,
            color: context.colorScheme.primary,
          ),
        ),
      );
    }
  }

  Widget _buildErrorContent(AdminOrderErrorState state) {
    if (state.existingOrders?.isNotEmpty == true) {
      final orders = state.existingOrders!;

      return SliverMainAxisGroup(
        slivers: [
          AppAnimatedSliverList(
            items: orders,
            itemBuilder: (order, index) => AdminOrderListItem(
              order: order,
              onTap: () => _goToOrderDetail(order.id.toString()),
              onStatusUpdate: (newStatus) =>
                  _updateOrderStatus(order.id.toString(), newStatus),
            ),
          ),
          SliverToBoxAdapter(
            child: buildLoadMoreErrorFooter(
              context,
              state.message,
              onRetry: () => context.read<AdminOrderBloc>().add(
                LoadMoreAdminOrdersEvent(),
              ),
            ),
          ),
        ],
      );
    }

    return getErrorSliverFromMessage(
      state.message,
      onRetry: _refreshOrders,
      showBackButton: false,
    );
  }

  Widget _buildFloatingActionButton() {
    return BlocBuilder<AdminOrderBloc, AdminOrderState>(
      builder: (context, state) {
        final shouldShowScrollToTop =
            state is AdminOrderLoadedState && state.orders.isNotEmpty;

        if (shouldShowScrollToTop) {
          return AppScrollToTopButton(
            scrollController: _scrollController,
            shouldShow: () =>
                state is AdminOrderLoadedState && state.orders.isNotEmpty,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  void _handleExportAction(String action) {
    switch (action) {
      case 'export_pdf':
        _exportOrdersPdf();
        break;
      case 'statistics':
        _loadStatistics();
        break;
    }
  }

  void _loadStatistics() {
    context.read<AdminOrderStatisticsBloc>().add(LoadOrderStatisticsEvent());
  }

  void _updateOrderStatus(String orderId, String newStatus) {
    final statusOption = _statusFilterOptions.firstWhere(
      (option) => option.value == newStatus,
      orElse: () => FilterOption(label: newStatus, value: newStatus),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: context.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                statusOption.icon ?? Icons.update,
                color: context.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            const Text('Update Status'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apakah Anda yakin ingin mengubah status pesanan ini?',
              style: TextStyle(color: context.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: context.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    statusOption.icon ?? Icons.circle,
                    size: 16,
                    color: context.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Status: ${statusOption.label}',
                    style: TextStyle(
                      color: context.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: TextStyle(color: context.colorScheme.onSurfaceVariant),
            ),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);

              context.read<AdminOrderBloc>().add(
                UpdateOrderStatusInListEvent(
                  orderId: orderId,
                  status: newStatus,
                ),
              );
            },
            child: const Text('Update Status'),
          ),
        ],
      ),
    );
  }

  void _goToOrderDetail(String orderId) {
    context.goToAdminOrderDetail(orderId);
  }

  void _toggleSearch() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;
      if (!_isSearchVisible) {
        _searchController.clear();
        _onSearch('');
      }
    });
  }

  void _refreshOrders() {
    context.read<AdminOrderBloc>().add(const RefreshAdminOrdersEvent());
  }

  void _exportOrdersPdf() {
    final currentState = context.read<AdminOrderBloc>().state;
    if (currentState is AdminOrderLoadedState && currentState.orders.isEmpty) {
      context.showErrorSnackBar('Tidak ada data pesanan untuk diexport');
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: context.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.picture_as_pdf,
                color: context.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            const Text('Export PDF'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apakah Anda ingin mengexport data pesanan ke PDF?',
              style: TextStyle(color: context.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),

            ..._buildActiveFiltersInfo(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Batal',
              style: TextStyle(color: context.colorScheme.onSurfaceVariant),
            ),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _performPdfExport();
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.download, size: 18),
                SizedBox(width: 8),
                Text('Export PDF'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActiveFiltersInfo() {
    final activeFilters = <Widget>[];

    if (_statusFilter != null) {
      final statusOption = _statusFilterOptions.firstWhere(
        (option) => option.value == _statusFilter,
        orElse: () => FilterOption(label: _statusFilter!, value: _statusFilter),
      );

      activeFilters.add(
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: context.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                statusOption.icon ?? Icons.circle,
                size: 14,
                color: context.colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: 4),
              Text(
                'Status: ${statusOption.label}',
                style: TextStyle(
                  fontSize: 12,
                  color: context.colorScheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_dateFromFilter != null || _dateToFilter != null) {
      String dateText = 'Periode: ';
      if (_dateFromFilter != null && _dateToFilter != null) {
        dateText += '$_dateFromFilter s/d $_dateToFilter';
      } else if (_dateFromFilter != null) {
        dateText += 'dari $_dateFromFilter';
      } else if (_dateToFilter != null) {
        dateText += 'sampai $_dateToFilter';
      }

      activeFilters.add(
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: context.colorScheme.tertiaryContainer,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.date_range,
                size: 14,
                color: context.colorScheme.onTertiaryContainer,
              ),
              const SizedBox(width: 4),
              Text(
                dateText,
                style: TextStyle(
                  fontSize: 12,
                  color: context.colorScheme.onTertiaryContainer,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_searchController.text.isNotEmpty) {
      activeFilters.add(
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceVariant,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search,
                size: 14,
                color: context.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                'Pencarian: "${_searchController.text}"',
                style: TextStyle(
                  fontSize: 12,
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (activeFilters.isEmpty) {
      activeFilters.add(
        Container(
          margin: const EdgeInsets.only(top: 4),
          child: Text(
            'Semua data pesanan akan diexport',
            style: TextStyle(
              fontSize: 12,
              color: context.colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }

    return activeFilters;
  }

  void _performPdfExport() {
    final currentState = context.read<AdminOrderBloc>().state;
    if (currentState is AdminOrderLoadedState && currentState.orders.isEmpty) {
      context.showErrorSnackBar('Tidak ada data pesanan untuk diexport');
      return;
    }

    _isCurrentlyExporting = true;

    final filters = <String, dynamic>{
      if (_searchController.text.isNotEmpty) 'search': _searchController.text,
      if (_statusFilter != null) 'status': _statusFilter,
      if (_dateFromFilter != null) 'date_from': _dateFromFilter,
      if (_dateToFilter != null) 'date_to': _dateToFilter,
      if (_userFilter != null) 'user_id': _userFilter,
    };

    context.read<AdminOrderBloc>().add(ExportOrdersPdfEvent(filters));
  }
}
