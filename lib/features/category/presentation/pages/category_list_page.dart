import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/widgets/app_animated_sliver_grid.dart';
import 'package:palmers/core/widgets/app_animated_sliver_list.dart';
import 'package:palmers/core/widgets/app_empty_state_widget.dart';
import 'package:palmers/core/widgets/app_filter_chips.dart';
import 'package:palmers/core/widgets/app_scroll_to_top_button.dart';
import 'package:palmers/core/widgets/app_search_and_filter_container.dart';
import 'package:palmers/core/widgets/app_search_bar.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import 'package:palmers/features/category/presentation/widgets/category_card_skeleton.dart';
import 'package:palmers/features/category/presentation/widgets/category_grid_skeleton.dart';
import 'package:palmers/features/category/presentation/widgets/category_list_item_skeleton.dart';
import 'package:palmers/features/category/presentation/widgets/category_list_skeleton.dart';
import '../../../../core/extensions/context_extension.dart';
import '../bloc/category_bloc.dart';
import '../bloc/category_event.dart';
import '../bloc/category_state.dart';
import '../widgets/category_card.dart';
import '../widgets/category_list_item.dart';

class CategoryListPage extends StatefulWidget {
  const CategoryListPage({super.key});
  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  Timer? _debounce;
  bool _isGridView = true;
  bool? _hasProductsFilter;
  bool _isSearchVisible = false;

  static final List<FilterOption<bool?>> _filterOptions = [
    FilterOption(label: 'Semua', value: null, icon: Icons.apps),
    FilterOption(label: 'Ada Produk', value: true, icon: Icons.inventory_2),
    FilterOption(
      label: 'Kosong',
      value: false,
      icon: Icons.inventory_2_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeAnimations();
    context.read<CategoryBloc>().add(const LoadCategoriesEvent());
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
      context.read<CategoryBloc>().add(LoadMoreCategoriesEvent());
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
      context.read<CategoryBloc>().add(
        LoadCategoriesEvent(
          refresh: true,
          search: query.isEmpty ? null : query,
          hasProducts: _hasProductsFilter,
        ),
      );
    });
  }

  void _onFilterChanged(bool? hasProducts) {
    setState(() {
      _hasProductsFilter = hasProducts;
    });
    context.read<CategoryBloc>().add(
      LoadCategoriesEvent(
        refresh: true,
        search: _searchController.text.isEmpty ? null : _searchController.text,
        hasProducts: hasProducts,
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
            title: 'Kategori',
            titleAnimation: _fadeAnimation,
            actions: [
              IconButton(
                icon: Icon(_isSearchVisible ? Icons.close : Icons.search),
                onPressed: _toggleSearch,
                tooltip: _isSearchVisible ? 'Tutup Pencarian' : 'Cari Kategori',
              ),
              IconButton(
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    _isGridView ? Icons.view_list : Icons.grid_view,
                    key: ValueKey(_isGridView),
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _isGridView = !_isGridView;
                  });
                },
                tooltip: _isGridView ? 'Tampilan List' : 'Tampilan Grid',
              ),
              const SizedBox(width: 8),
            ],
          ),

          AppSearchAndFilterContainer(
            isVisible: _isSearchVisible,
            slideAnimation: _slideAnimation,
            searchField: AppSearchBar(
              controller: _searchController,
              hintText: 'Cari kategori favorit Anda...',
              onChanged: _onSearch,
              onClear: () => _onSearch(''),
            ),
            filterSection: AppFilterChips<bool?>(
              options: _filterOptions,
              selectedValue: _hasProductsFilter,
              onChanged: _onFilterChanged,
              leadingIcon: Icon(
                Icons.filter_list,
                size: 20,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),

          _buildCategoryContent(),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildCategoryContent() {
    return BlocConsumer<CategoryBloc, CategoryState>(
      listener: (context, state) {
        if (state is CategoryErrorState) {
          if (state.errorType == CategoryStateType.loadMore) {
            context.showErrorSnackBar('Gagal memuat data selanjutnya');
          }
        }
      },
      builder: (context, state) {
        return switch (state) {
          CategoryInitialState() => _buildLoadingSkeletons(),
          CategoryLoadingState() => _buildLoadingSkeletons(),
          CategoryLoadedState() => _buildLoadedContent(state),
          CategoryErrorState() => _buildErrorContent(state),
          _ => _buildLoadingSkeletons(),
        };
      },
    );
  }

  Widget _buildLoadedContent(CategoryLoadedState state) {
    if (state.categories.isEmpty) {
      return _buildEmptyState().toSliver();
    }

    if (_isGridView) {
      return AppAnimatedSliverGrid(
        items: state.categories,
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        isLoading: state.isLoadingMore,
        skeletonBuilder: () => const CategoryCardSkeleton(),
        skeletonCount: 2,
        itemBuilder: (category, index) => CategoryCard(
          category: category,
          onTap: () => context.goToCategoryDetail(category.slug),
        ),
      );
    } else {
      return AppAnimatedSliverList(
        items: state.categories,
        isLoading: state.isLoadingMore,
        skeletonBuilder: () => const CategoryListItemSkeleton(),
        skeletonCount: 3,
        itemBuilder: (category, index) => CategoryListItem(
          category: category,
          onTap: () => context.goToCategoryDetail(category.slug),
        ),
      );
    }
  }

  AppEmptyStateWidget _buildEmptyState() {
    final String? searchQuery = _searchController.text.isEmpty
        ? null
        : _searchController.text;
    final bool hasActiveFilters = _hasProductsFilter != null;

    if (searchQuery != null) {
      return AppEmptyStateWidget.search(
        query: searchQuery,
        onClearSearch: () {
          _searchController.clear();
          _onSearch('');
        },
        onRefresh: _refreshCategories,
      );
    } else if (hasActiveFilters) {
      return AppEmptyStateWidget.filter(
        onClearFilters: () {
          setState(() {
            _hasProductsFilter = null;
          });
          context.read<CategoryBloc>().add(
            const LoadCategoriesEvent(refresh: true),
          );
        },
        onRefresh: _refreshCategories,
      );
    } else {
      return AppEmptyStateWidget.category(onRefresh: _refreshCategories);
    }
  }

  Widget _buildErrorContent(CategoryErrorState state) {
    if (state.existingCategories?.isNotEmpty == true) {
      return _buildContentWithError(state);
    }

    return getErrorSliverFromMessage(
      state.message,
      onRetry: _refreshCategories,
      showBackButton: false,
    );
  }

  Widget _buildContentWithError(CategoryErrorState state) {
    final categories = state.existingCategories!;

    return SliverMainAxisGroup(
      slivers: [
        _isGridView
            ? AppAnimatedSliverGrid(
                items: categories,
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                itemBuilder: (category, index) => CategoryCard(
                  category: category,
                  onTap: () => context.goToCategoryDetail(category.slug),
                ),
              )
            : AppAnimatedSliverList(
                items: categories,
                itemBuilder: (category, index) => CategoryListItem(
                  category: category,
                  onTap: () => context.goToCategoryDetail(category.slug),
                ),
              ),
        SliverToBoxAdapter(
          child: buildLoadMoreErrorFooter(
            context,
            state.message,
            onRetry: _refreshCategories,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSkeletons() {
    return _isGridView
        ? const CategoryGridSkeleton()
        : const CategoryListSkeleton();
  }

  Widget _buildFloatingActionButton() {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        if (state is CategoryLoadedState && state.categories.isNotEmpty) {
          return AppScrollToTopButton(
            scrollController: _scrollController,
            shouldShow: () => state.categories.isNotEmpty,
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

  void _refreshCategories() {
    context.read<CategoryBloc>().add(const RefreshCategoriesEvent());
  }
}
