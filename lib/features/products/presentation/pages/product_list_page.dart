import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/widgets/app_animated_sliver_grid.dart';
import 'package:palmers/core/widgets/app_empty_state_widget.dart';
import 'package:palmers/core/widgets/app_filter_chips.dart';
import 'package:palmers/core/widgets/app_scroll_to_top_button.dart';
import 'package:palmers/core/widgets/app_search_and_filter_container.dart';
import 'package:palmers/core/widgets/app_search_bar.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import 'package:palmers/features/products/presentation/widgets/product_card_skeleton.dart';
import 'package:palmers/features/products/presentation/widgets/product_grid_skeleton.dart';
import '../../../../core/extensions/context_extension.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/product_card.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  Timer? _debounce;
  bool? _inStockFilter;
  String? _sortBy;
  bool _isSearchVisible = false;

  static final List<FilterOption<bool?>> _stockFilterOptions = [
    FilterOption(label: 'Semua', value: null, icon: Icons.inventory),
    FilterOption(label: 'Tersedia', value: true, icon: Icons.check_circle),
    FilterOption(label: 'Habis', value: false, icon: Icons.cancel),
  ];

  static final List<FilterOption<String?>> _sortOptions = [
    FilterOption(label: 'Terbaru', value: 'latest', icon: Icons.schedule),
    FilterOption(label: 'Terlama', value: 'oldest', icon: Icons.history),

    FilterOption(
      label: 'Harga Terendah',
      value: 'price_asc',
      icon: Icons.arrow_upward,
    ),
    FilterOption(
      label: 'Harga Tertinggi',
      value: 'price_desc',
      icon: Icons.arrow_downward,
    ),

    FilterOption(
      label: 'Nama A–Z',
      value: 'name_asc',
      icon: Icons.sort_by_alpha,
    ),
    FilterOption(
      label: 'Nama Z–A',
      value: 'name_desc',
      icon: Icons.sort_by_alpha,
    ),

    FilterOption(
      label: 'Rating Tertinggi',
      value: 'rating_high',
      icon: Icons.star,
    ),
    FilterOption(
      label: 'Rating Terendah',
      value: 'rating_low',
      icon: Icons.star_border,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeAnimations();
    context.read<ProductBloc>().add(const LoadProductsEvent());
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
      context.read<ProductBloc>().add(LoadMoreProductsEvent());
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
      context.read<ProductBloc>().add(
        LoadProductsEvent(
          refresh: true,
          search: query.isEmpty ? null : query,
          inStock: _inStockFilter,
          sortBy: _sortBy,
        ),
      );
    });
  }

  void _onStockFilterChanged(bool? inStock) {
    setState(() {
      _inStockFilter = inStock;
    });
    context.read<ProductBloc>().add(
      LoadProductsEvent(
        refresh: true,
        search: _searchController.text.isEmpty ? null : _searchController.text,
        inStock: inStock,
        sortBy: _sortBy,
      ),
    );
  }

  void _onSortChanged(String? sortBy) {
    setState(() {
      _sortBy = sortBy;
    });
    context.read<ProductBloc>().add(
      SortProductsEvent(sortBy: sortBy ?? 'latest'),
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
            title: 'Produk',
            titleAnimation: _fadeAnimation,
            actions: [
              IconButton(
                icon: Icon(_isSearchVisible ? Icons.close : Icons.search),
                onPressed: _toggleSearch,
                tooltip: _isSearchVisible ? 'Tutup Pencarian' : 'Cari Produk',
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.sort),
                tooltip: 'Urutkan',
                onSelected: _onSortChanged,
                itemBuilder: (context) => _sortOptions.map((option) {
                  return PopupMenuItem<String>(
                    value: option.value,
                    child: Row(
                      children: [
                        Icon(option.icon, size: 20),
                        const SizedBox(width: 8),
                        Text(option.label),
                        if (_sortBy == option.value) ...[
                          const Spacer(),
                          Icon(Icons.check, color: context.colorScheme.primary),
                        ],
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(width: 8),
            ],
          ),

          AppSearchAndFilterContainer(
            isVisible: _isSearchVisible,
            slideAnimation: _slideAnimation,
            searchField: AppSearchBar(
              controller: _searchController,
              hintText: 'Cari produk favorit Anda...',
              onChanged: _onSearch,
              onClear: () => _onSearch(''),
            ),
            filterSection: AppFilterChips<bool?>(
              options: _stockFilterOptions,
              selectedValue: _inStockFilter,
              onChanged: _onStockFilterChanged,
              leadingIcon: Icon(
                Icons.filter_list,
                size: 20,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),

          _buildProductContent(),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildProductContent() {
    return BlocConsumer<ProductBloc, ProductState>(
      listener: (context, state) {
        if (state is ProductErrorState) {
          if (state.errorType == ProductStateType.loadMore) {
            context.showErrorSnackBar('Gagal memuat data selanjutnya');
          }
        }
      },
      builder: (context, state) {
        return switch (state) {
          ProductInitialState() => _buildLoadingSkeletons(),
          ProductLoadingState() => _buildLoadingSkeletons(),
          ProductLoadedState() => _buildLoadedContent(state),
          ProductErrorState() => _buildErrorContent(state),
          _ => _buildLoadingSkeletons(),
        };
      },
    );
  }

  Widget _buildLoadedContent(ProductLoadedState state) {
    if (state.products.isEmpty) {
      return _buildEmptyState().toSliver();
    }

    return AppAnimatedSliverGrid(
      items: state.products,
      crossAxisCount: 2,
      childAspectRatio: 0.45,
      isLoading: state.isLoadingMore,
      skeletonBuilder: () => const ProductCardSkeleton(),
      skeletonCount: 2,
      itemBuilder: (product, index) => ProductCard(
        product: product,
        onTap: () => context.goToProductDetail(product.slug),
      ),
    );
  }

  AppEmptyStateWidget _buildEmptyState() {
    final String? searchQuery = _searchController.text.isEmpty
        ? null
        : _searchController.text;
    final bool hasActiveFilters = _inStockFilter != null || _sortBy != null;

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
            _inStockFilter = null;
            _sortBy = null;
          });
          context.read<ProductBloc>().add(
            const LoadProductsEvent(refresh: true),
          );
        },
        onRefresh: _refreshProducts,
      );
    } else {
      return AppEmptyStateWidget.product(onRefresh: _refreshProducts);
    }
  }

  Widget _buildErrorContent(ProductErrorState state) {
    if (state.existingProducts?.isNotEmpty == true) {
      return _buildContentWithError(state);
    }

    return getErrorSliverFromMessage(
      state.message,
      onRetry: _refreshProducts,
      showBackButton: false,
    );
  }

  Widget _buildContentWithError(ProductErrorState state) {
    final products = state.existingProducts!;

    return SliverMainAxisGroup(
      slivers: [
        AppAnimatedSliverGrid(
          items: products,
          crossAxisCount: 2,
          childAspectRatio: 0.45,
          itemBuilder: (product, index) => ProductCard(
            product: product,
            onTap: () => context.goToProductDetail(product.slug),
          ),
        ),
        SliverToBoxAdapter(
          child: buildLoadMoreErrorFooter(
            context,
            state.message,
            onRetry: _refreshProducts,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSkeletons() {
    return const ProductGridSkeleton();
  }

  Widget _buildFloatingActionButton() {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoadedState && state.products.isNotEmpty) {
          return AppScrollToTopButton(
            scrollController: _scrollController,
            shouldShow: () => state.products.isNotEmpty,
          );
        }
        return const SizedBox.shrink();
      },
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
    context.read<ProductBloc>().add(const RefreshProductsEvent());
  }
}
