// lib/features/admin/presentation/pages/admin_product_list_page.dart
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
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_event.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_state.dart';
import 'package:palmers/features/admin/presentation/widgets/product/admin_product_list_item.dart';
import 'package:palmers/features/admin/presentation/widgets/product/admin_product_list_skeleton.dart';

class AdminProductListPage extends StatefulWidget {
  const AdminProductListPage({super.key});

  @override
  State<AdminProductListPage> createState() => _AdminProductListPageState();
}

class _AdminProductListPageState extends State<AdminProductListPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  Timer? _debounce;
  bool _isSearchVisible = false;
  bool? _isActiveFilter;
  bool? _inStockFilter;
  int? _categoryFilter;
  String? _sortByFilter;

  // Filter options untuk admin
  static final List<FilterOption<bool?>> _statusFilterOptions = [
    FilterOption(label: 'Semua Status', value: null, icon: Icons.apps),
    FilterOption(label: 'Aktif', value: true, icon: Icons.check_circle),
    FilterOption(label: 'Nonaktif', value: false, icon: Icons.cancel),
  ];

  static final List<FilterOption<bool?>> _stockFilterOptions = [
    FilterOption(label: 'Semua Stok', value: null, icon: Icons.inventory),
    FilterOption(label: 'Tersedia', value: true, icon: Icons.inventory_2),
    FilterOption(
      label: 'Habis',
      value: false,
      icon: Icons.inventory_2_outlined,
    ),
  ];

  static final List<FilterOption<String?>> _sortOptions = [
    FilterOption(label: 'Terbaru', value: 'newest', icon: Icons.new_releases),
    FilterOption(
      label: 'Nama A-Z',
      value: 'name_asc',
      icon: Icons.sort_by_alpha,
    ),
    FilterOption(
      label: 'Nama Z-A',
      value: 'name_desc',
      icon: Icons.sort_by_alpha,
    ),
    FilterOption(
      label: 'Harga Rendah',
      value: 'price_asc',
      icon: Icons.trending_down,
    ),
    FilterOption(
      label: 'Harga Tinggi',
      value: 'price_desc',
      icon: Icons.trending_up,
    ),
    FilterOption(
      label: 'Stok Sedikit',
      value: 'stock_asc',
      icon: Icons.inventory_outlined,
    ),
    FilterOption(
      label: 'Stok Banyak',
      value: 'stock_desc',
      icon: Icons.inventory,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeAnimations();

    context.read<AdminProductBloc>().add(
      const LoadAdminProductsEvent(refresh: true),
    );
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
      context.read<AdminProductBloc>().add(LoadMoreAdminProductsEvent());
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
      context.read<AdminProductBloc>().add(
        LoadAdminProductsEvent(
          refresh: true,
          search: query.isEmpty ? null : query,
          isActive: _isActiveFilter,
          inStock: _inStockFilter,
          categoryId: _categoryFilter,
          sortBy: _sortByFilter,
        ),
      );
    });
  }

  void _applyFilters() {
    context.read<AdminProductBloc>().add(
      LoadAdminProductsEvent(
        refresh: true,
        search: _searchController.text.isEmpty ? null : _searchController.text,
        isActive: _isActiveFilter,
        inStock: _inStockFilter,
        categoryId: _categoryFilter,
        sortBy: _sortByFilter,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          AppSliverAppBar(
            title: 'Kelola Produk',
            titleAnimation: _fadeAnimation,
            actions: [
              IconButton(
                icon: Icon(_isSearchVisible ? Icons.close : Icons.search),
                onPressed: _toggleSearch,
                tooltip: _isSearchVisible ? 'Tutup Pencarian' : 'Cari Produk',
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: context.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.add,
                      color: context.colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  onPressed: () => context.goToAdminProductUpsert(),
                  tooltip: 'Tambah Produk',
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),

          // Search and Filter Container
          AppSearchAndFilterContainer(
            isVisible: _isSearchVisible,
            slideAnimation: _slideAnimation,
            searchField: AppSearchBar(
              controller: _searchController,
              hintText: 'Cari produk untuk dikelola...',
              onChanged: _onSearch,
              onClear: () => _onSearch(''),
            ),
            filterSection: _buildFilterSection(),
          ),

          _buildProductContent(),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildFilterSection() {
    return Column(
      children: [
        // Status and Stock Filters Row
        Row(
          children: [
            Icon(
              Icons.filter_list,
              size: 20,
              color: context.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppFilterChips<bool?>(
                options: _statusFilterOptions,
                selectedValue: _isActiveFilter,
                onChanged: (value) {
                  setState(() {
                    _isActiveFilter = value;
                  });
                  _applyFilters();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Stock Filter Row
        Row(
          children: [
            Icon(
              Icons.inventory,
              size: 20,
              color: context.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppFilterChips<bool?>(
                options: _stockFilterOptions,
                selectedValue: _inStockFilter,
                onChanged: (value) {
                  setState(() {
                    _inStockFilter = value;
                  });
                  _applyFilters();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Sort Options Row
        Row(
          children: [
            Icon(
              Icons.sort,
              size: 20,
              color: context.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppFilterChips<String?>(
                options: _sortOptions,
                selectedValue: _sortByFilter,
                onChanged: (value) {
                  setState(() {
                    _sortByFilter = value;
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

  Widget _buildProductContent() {
    return BlocConsumer<AdminProductBloc, AdminProductState>(
      listener: (context, state) {
        if (state is AdminProductErrorState) {
          if (state.errorType == AdminProductStateType.loadMore) {
            context.showErrorSnackBar('Gagal memuat data selanjutnya');
          } else if (state.errorType == AdminProductStateType.delete) {
            context.showErrorSnackBar(state.message);
          }
        } else if (state is AdminProductActionSuccessState &&
            state.actionType == AdminProductActionType.delete) {
          context.showSuccessSnackBar(state.message);
        }
      },
      builder: (context, state) {
        return switch (state) {
          AdminProductInitialState() => const AdminProductListSkeleton(),
          AdminProductLoadingState() => _buildLoadingContent(state),
          AdminProductLoadedState() => _buildLoadedContent(state),
          AdminProductErrorState() => _buildErrorContent(state),
          AdminProductActionSuccessState() => const AdminProductListSkeleton(),
          _ => const AdminProductListSkeleton(),
        };
      },
    );
  }

  Widget _buildLoadingContent(AdminProductLoadingState state) {
    if (state.type == AdminProductStateType.delete) {
      return _buildLoadedContentFromPreviousState();
    }
    return const AdminProductListSkeleton();
  }

  Widget _buildLoadedContentFromPreviousState() {
    return const AdminProductListSkeleton();
  }

  Widget _buildLoadedContent(AdminProductLoadedState state) {
    if (state.products.isEmpty) {
      return _buildEmptyState().toSliver();
    }

    return AppAnimatedSliverList(
      items: state.products,
      isLoading: state.isLoadingMore,
      skeletonBuilder: () => const AdminProductListItemSkeleton(),
      skeletonCount: 3,
      itemBuilder: (product, index) => AdminProductListItem(
        product: product,
        onEdit: () =>
            context.goToAdminProductUpsert(productId: product.id.toString()),
        onDelete: () => _deleteProduct(product.id.toString()),
      ),
    );
  }

  AppEmptyStateWidget _buildEmptyState() {
    final String? searchQuery = _searchController.text.isEmpty
        ? null
        : _searchController.text;
    final bool hasActiveFilters =
        _isActiveFilter != null ||
        _inStockFilter != null ||
        _categoryFilter != null ||
        _sortByFilter != null;

    if (searchQuery != null) {
      return AppEmptyStateWidget.search(
        query: searchQuery,
        onClearSearch: () {
          _searchController.clear();
          _onSearch('');
        },
        onRefresh: _refreshProducts,
      );
    } else if (hasActiveFilters) {
      return AppEmptyStateWidget.filter(
        onClearFilters: () {
          setState(() {
            _isActiveFilter = null;
            _inStockFilter = null;
            _categoryFilter = null;
            _sortByFilter = null;
          });
          context.read<AdminProductBloc>().add(
            const LoadAdminProductsEvent(refresh: true),
          );
        },
        onRefresh: _refreshProducts,
      );
    } else {
      return AppEmptyStateWidget(
        type: EmptyStateType.general,
        title: 'Belum Ada Produk',
        message: 'Tambahkan produk baru untuk memulai menjual produk Anda.',
        buttonText: 'Tambah Produk',
        onAction: () => context.goToAdminProductUpsert(),
        customIcon: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.inventory_outlined,
            size: 48,
            color: context.colorScheme.primary,
          ),
        ),
      );
    }
  }

  Widget _buildErrorContent(AdminProductErrorState state) {
    if (state.existingProducts?.isNotEmpty == true) {
      final products = state.existingProducts!;

      return SliverMainAxisGroup(
        slivers: [
          AppAnimatedSliverList(
            items: products,
            itemBuilder: (product, index) => AdminProductListItem(
              product: product,
              onEdit: () => context.goToAdminProductUpsert(
                productId: product.id.toString(),
              ),
              onDelete: () => _deleteProduct(product.id.toString()),
            ),
          ),
          if (state.errorType == AdminProductStateType.loadMore)
            SliverToBoxAdapter(
              child: buildLoadMoreErrorFooter(
                context,
                state.message,
                onRetry: () => context.read<AdminProductBloc>().add(
                  LoadMoreAdminProductsEvent(),
                ),
              ),
            ),
        ],
      );
    }

    return getErrorSliverFromMessage(
      state.message,
      onRetry: _refreshProducts,
      showBackButton: false,
    );
  }

  Widget _buildFloatingActionButton() {
    return BlocBuilder<AdminProductBloc, AdminProductState>(
      builder: (context, state) {
        final shouldShowScrollToTop =
            state is AdminProductLoadedState && state.products.isNotEmpty;

        final shouldShowAddButton = !_isSearchVisible;

        if (shouldShowScrollToTop) {
          return AppScrollToTopButton(
            scrollController: _scrollController,
            shouldShow: () =>
                state is AdminProductLoadedState && state.products.isNotEmpty,
          );
        }

        if (shouldShowAddButton) {
          return FloatingActionButton.extended(
            onPressed: () => context.goToAdminProductUpsert(),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Produk'),
            backgroundColor: context.colorScheme.primary,
            foregroundColor: context.colorScheme.onPrimary,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  void _deleteProduct(String productId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.warning_outlined, color: Colors.red.shade600),
            ),
            const SizedBox(width: 12),
            const Text('Hapus Produk'),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin menghapus produk ini? Aksi ini tidak dapat dibatalkan dan akan mempengaruhi semua data terkait produk.',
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
            onPressed: () {
              Navigator.pop(context);
              context.read<AdminProductBloc>().add(
                DeleteProductEvent(productId),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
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

  void _refreshProducts() {
    context.read<AdminProductBloc>().add(const RefreshAdminProductsEvent());
  }
}

// Skeleton item yang dapat diakses dari luar
class _AdminProductListItemSkeleton extends StatelessWidget {
  const _AdminProductListItemSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 20,
                  decoration: BoxDecoration(
                    color: context.colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 150,
                  height: 16,
                  decoration: BoxDecoration(
                    color: context.colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 100,
                  height: 14,
                  decoration: BoxDecoration(
                    color: context.colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
